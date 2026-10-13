# frozen_string_literal: true

class OrdersController < ApplicationController
  before_action :block_admin_purchases
  before_action :require_login, only: :index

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
        @order.order_items.build(product: product, quantity: item.quantity, unit_price: product.price)
      end
      unless @order.errors.any? || @order.save
        raise ActiveRecord::Rollback
      end

      @order.order_items.each do |order_item|
        StockMovement.create!(
          product: order_item.product,
          movement_type: "egreso",
          quantity: order_item.quantity,
          reason: "Venta online - Pedido ##{@order.id}"
        )
      end
    end

    if @order.persisted?
      session[:cart] = {}
      MailerDeliveryService.deliver(OrderMailer.order_request(@order))
      MailerDeliveryService.deliver(OrderMailer.order_confirmation(@order))
      redirect_to order_path(@order), notice: "Compra realizada correctamente. Te contactaremos para coordinar pago y entrega."
    else
      @items = cart_items
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @order = current_user ? current_user.orders.find(params[:id]) : Order.find(params[:id])
  end

  private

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
