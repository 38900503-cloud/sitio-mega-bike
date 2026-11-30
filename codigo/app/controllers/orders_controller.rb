# frozen_string_literal: true

class OrdersController < ApplicationController
  before_action :block_admin_purchases, only: %i[new create]
  before_action :require_login, only: %i[index cancel]

  CartItem = Struct.new(:product, :quantity, keyword_init: true)

  def index
    @orders = current_user.orders.includes(:order_items).order(created_at: :desc)
    @custom_quotes = current_user.custom_quotes.order(created_at: :desc)
    @appointments = current_user.appointments.order(created_at: :desc)
  end

  def new
    @items = cart_items
    @order = Order.new(customer_name: current_user&.name, customer_email: current_user&.email)
    redirect_to products_path, alert: "Tu carrito esta vacio." if @items.empty?
  end

  def create
    items = cart_items
    if items.empty?
      redirect_to products_path, alert: "Tu carrito esta vacio."
      return
    end

    @order = Order.new(order_params.merge(user: current_user, status: "pending"))

    Order.transaction do
      items.each do |item|
        product = Product.lock.find(item.product.id)
        if product.stock < item.quantity || !product.active
          @order.errors.add(:base, "El producto #{product.name} no tiene stock suficiente.")
          raise ActiveRecord::Rollback
        end
        @order.order_items.build(product: product, quantity: item.quantity, unit_price: product.precio_final)
      end
      unless @order.errors.any? || @order.save
        raise ActiveRecord::Rollback
      end

      @order.order_items.each do |order_item|
        StockMovement.create!(
          product: order_item.product,
          movement_type: "egreso",
          quantity: order_item.quantity,
          voucher_type: "Venta online",
          reason: "Pedido ##{@order.id}"
        )
      end

      @order.log_event!("creado", "#{@order.order_items.count} producto(s), total $#{@order.total.to_i}")
      @order.log_event!("stock_descontado", @order.order_items.map { |oi| "#{oi.product.name} x#{oi.quantity}" }.join(", "))
      @order.log_event!("factura_generada", "#{@order.invoice_type} #{@order.invoice_number}")
    end

    if @order.persisted?
      session[:cart] = {}
      persist_cart_to_user!

      admin_mail_ok = MailerDeliveryService.deliver(OrderMailer.order_request(@order))
      @order.log_event!("mail_admin", admin_mail_ok ? "Enviado correctamente" : "Fallo el envio")

      client_mail_ok = MailerDeliveryService.deliver(OrderMailer.order_confirmation(@order))
      @order.log_event!("mail_cliente", client_mail_ok ? "Enviado correctamente" : "Fallo el envio")

      redirect_to order_path(@order), notice: "Compra realizada correctamente. Te contactaremos para coordinar pago y entrega."
    else
      @items = cart_items
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @order = find_order
  end

  def invoice
    @order = find_order
    render layout: false
  end

  def cancel
    @order = current_user.orders.find(params[:id])

    unless @order.status == "pending"
      redirect_to order_path(@order), alert: "Solo se puede cancelar un pedido mientras esta pendiente."
      return
    end

    @order.cancelar_y_reponer_stock!("cancelado por el cliente")

    cliente_mail_ok = MailerDeliveryService.deliver(OrderMailer.order_cancelled_customer(@order))
    @order.log_event!("mail_cliente", "Cancelación: #{cliente_mail_ok ? "enviado correctamente" : "fallo el envio"}")

    admin_mail_ok = MailerDeliveryService.deliver(OrderMailer.order_cancelled_admin(@order))
    @order.log_event!("mail_admin", "Cancelación: #{admin_mail_ok ? "enviado correctamente" : "fallo el envio"}")

    redirect_to order_path(@order), notice: "Tu pedido fue cancelado."
  end

  private

  def find_order
    return Order.find(params[:id]) if admin?

    current_user ? current_user.orders.find(params[:id]) : Order.find(params[:id])
  end

  def order_params
    params.require(:order).permit(:customer_name, :customer_email, :customer_phone, :delivery_notes)
  end

  def cart
    session[:cart] ||= {}
  end

  def cart_items
    products = Product.where(id: cart.keys)
    products.map do |p|
      CartItem.new(product: p, quantity: cart[p.id.to_s].to_i)
    end
  end
end
