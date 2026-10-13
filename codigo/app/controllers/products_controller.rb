# frozen_string_literal: true

class ProductsController < ApplicationController
  def index
    base = Product.available.includes(:brand, :category)

    @brands = Brand.joins(:products).merge(Product.available).distinct.order(:name)
    @categories = Category.joins(:products).merge(Product.available).distinct.order(:name)

    q = params[:q].to_s.strip
    brand_id = params[:brand].to_s.strip
    category_id = params[:category].to_s.strip
    min_price = params[:min_price].to_s.strip
    max_price = params[:max_price].to_s.strip
    sort = params[:sort].to_s.strip

    @products = base
    if q != ""
      qd = q.downcase
      like = "%#{qd}%"
      @products = @products.where(
        "lower(name) LIKE ? OR coalesce(lower(description), '') LIKE ?",
        like,
        like
      )
    end
    @products = @products.where(brand_id: brand_id) if brand_id != ""
    @products = @products.where(category_id: category_id) if category_id != ""

    min_val = Float(min_price, exception: false)
    max_val = Float(max_price, exception: false)
    @products = @products.where("price >= ?", min_val) if min_val
    @products = @products.where("price <= ?", max_val) if max_val

    @products =
      case sort
      when "price_asc" then @products.order(price: :asc)
      when "price_desc" then @products.order(price: :desc)
      else
        @products.order(:name)
      end
  end

  def show
    @product = Product.includes(:brand, :category).find(params[:id])
  end
end
