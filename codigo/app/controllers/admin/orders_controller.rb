module Admin
  class OrdersController < ApplicationController
    before_action :require_admin
    before_action :set_order, only: %i[show update]

    def index
      @orders = Order.includes(:user, :order_items).order(created_at: :desc)
    end

    def show; end

    def update
      estado_anterior = @order.status
      if @order.update(status_params)
        @order.log_event!("estado_cambiado", "De #{estado_anterior} a #{@order.status}") if @order.status != estado_anterior
        redirect_to admin_order_path(@order), notice: "Estado actualizado."
      else
        redirect_to admin_order_path(@order), alert: @order.errors.full_messages.to_sentence
      end
    end

    private

    def set_order
      @order = Order.find(params[:id])
    end

    def status_params
      params.require(:order).permit(:status)
    end
  end
end
