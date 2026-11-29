# frozen_string_literal: true

module Admin
  class ProductsController < ApplicationController
    before_action :require_admin
    before_action :set_product, only: %i[show edit update destroy]
    before_action :load_taxonomy, only: %i[index new edit create update]

    def index
      # Los productos sin stock van primero, para que salten a la vista.
      @products = Product.includes(:brand, :category)
                          .order(Arel.sql("CASE WHEN stock = 0 THEN 0 ELSE 1 END"), created_at: :desc)
    end

    def show; end

    def new
      @product = Product.new
    end

    def create
      @product = Product.new(product_params)
      if @product.save
        redirect_to admin_product_path(@product), notice: "Producto creado."
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit; end

    def update
      @product.assign_attributes(product_params.except(:stock))
      if @product.save
        redirect_to admin_product_path(@product), notice: "Producto actualizado."
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @product.destroy
      redirect_to admin_products_path, notice: "Producto eliminado."
    end

    private

    def set_product
      @product = Product.find(params[:id])
    end

    def product_params
      params.require(:product).permit(:name, :description, :price, :stock, :active, :image_url, :brand_id, :category_id)
    end

    def load_taxonomy
      @brands = Brand.order(:name)
      @categories = Category.order(:name)
    end
  end
end
