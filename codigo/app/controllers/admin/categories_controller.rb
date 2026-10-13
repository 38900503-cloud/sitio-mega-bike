module Admin
  class CategoriesController < ApplicationController
    before_action :require_admin
    before_action :set_category, only: %i[edit update destroy]
    def index; @categories = Category.order(:name); end
    def new; @category = Category.new; end
    def create; @category = Category.new(category_params); save_and_redirect; end
    def edit; end
    def update; @category.assign_attributes(category_params); save_and_redirect; end
    def destroy
      if @category.destroy
        redirect_to admin_categories_path, notice: "Categoria eliminada."
      else
        redirect_to admin_categories_path, alert: @category.errors.full_messages.to_sentence
      end
    end
    private
    def set_category; @category = Category.find(params[:id]); end
    def category_params; params.require(:category).permit(:name); end
    def save_and_redirect
      if @category.save then redirect_to admin_categories_path, notice: "Categoria guardada." else render(@category.new_record? ? :new : :edit, status: :unprocessable_entity) end
    end
  end
end
