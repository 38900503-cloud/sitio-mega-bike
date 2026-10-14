# frozen_string_literal: true

module Admin
  class StockMovementsController < ApplicationController
    before_action :require_admin
    before_action :set_product

    def index
      @movements = @product.stock_movements.includes(:user, :supplier).order(created_at: :desc)
    end

    def new
      @movement = @product.stock_movements.new(movement_type: "ingreso")
      @supplier_names = Supplier.order(:name).pluck(:name)
    end

    def create
      @movement = @product.stock_movements.new(movement_params)
      @movement.user = current_user

      if @movement.save
        redirect_to admin_product_stock_movements_path(@product), notice: "Movimiento registrado. Stock actual: #{@product.reload.stock}."
      else
        @supplier_names = Supplier.order(:name).pluck(:name)
        render :new, status: :unprocessable_entity
      end
    end

    private

    def set_product
      @product = Product.find(params[:product_id])
    end

    def movement_params
      params.require(:stock_movement).permit(:movement_type, :quantity, :voucher_type, :voucher_number, :reason, :supplier_name)
    end
  end
end
