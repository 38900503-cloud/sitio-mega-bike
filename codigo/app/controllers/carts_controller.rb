# frozen_string_literal: true

class CartsController < ApplicationController
  before_action :block_admin_purchases

  CartItem = Struct.new(:product, :quantity, keyword_init: true)

  def show
    @cart = cart
    @items = cart_items
  end

  MAX_QUANTITY_PER_PRODUCT = 50

  def add_item
    product = Product.find_by(id: params[:product_id])

    unless product
      respond_to do |format|
        format.html { redirect_back fallback_location: products_path, alert: "Producto no encontrado." }
        format.json { render json: { ok: false, error: "Producto no encontrado." }, status: :not_found }
      end
      return
    end

    pid = product.id.to_s
    qty = params[:quantity].to_i
    qty = 1 if qty < 1
    qty = MAX_QUANTITY_PER_PRODUCT if qty > MAX_QUANTITY_PER_PRODUCT

    limite = [product.stock, MAX_QUANTITY_PER_PRODUCT].min
    cantidad_previa = cart[pid] || 0
    nuevo_total = cantidad_previa + qty
    cantidad_final = [nuevo_total, limite].min
    cart[pid] = cantidad_final
    session[:cart] = cart
    persist_cart_to_user!

    mensaje = if cantidad_final <= 0
      cart.delete(pid)
      session[:cart] = cart
      persist_cart_to_user!
      "#{product.name} no tiene stock disponible."
    elsif cantidad_final == cantidad_previa
      "Ya tenés en el carrito todo el stock disponible de #{product.name} (#{limite})."
    elsif cantidad_final < nuevo_total
      "Agregamos hasta el máximo disponible: #{cantidad_final} unidad(es) de #{product.name}."
    else
      "Producto agregado al carrito."
    end

    respond_to do |format|
      format.html { redirect_back fallback_location: products_path, notice: mensaje }
      format.json { render json: { ok: cantidad_final > 0, cart_count: cart_count, message: mensaje, maxed: cantidad_final >= limite } }
    end
  end

  def remove_item
    pid = params[:product_id].to_s
    cart.delete(pid)
    session[:cart] = cart
    persist_cart_to_user!
    redirect_to cart_path, notice: "Producto quitado del carrito."
  end

  def clear
    session[:cart] = {}
    persist_cart_to_user!
    redirect_to cart_path, notice: "Carrito vaciado."
  end

  private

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
