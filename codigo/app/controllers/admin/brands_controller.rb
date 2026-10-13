module Admin
  class BrandsController < ApplicationController
    before_action :require_admin
    before_action :set_brand, only: %i[edit update destroy]
    def index; @brands = Brand.order(:name); end
    def new; @brand = Brand.new; end
    def create; @brand = Brand.new(brand_params); save_and_redirect; end
    def edit; end
    def update; @brand.assign_attributes(brand_params); save_and_redirect; end
    def destroy
      if @brand.destroy
        redirect_to admin_brands_path, notice: "Marca eliminada."
      else
        redirect_to admin_brands_path, alert: @brand.errors.full_messages.to_sentence
      end
    end
    private
    def set_brand; @brand = Brand.find(params[:id]); end
    def brand_params; params.require(:brand).permit(:name); end
    def save_and_redirect
      if @brand.save then redirect_to admin_brands_path, notice: "Marca guardada." else render(@brand.new_record? ? :new : :edit, status: :unprocessable_entity) end
    end
  end
end
