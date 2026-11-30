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
      nuevo_estado = status_params[:status]

      if nuevo_estado == "confirmed" && estado_anterior != "confirmed"
        confirmar_venta(estado_anterior)
      elsif nuevo_estado == "cancelled" && estado_anterior != "cancelled"
        cancelar_y_reponer_stock(estado_anterior)
      else
        actualizar_estado(estado_anterior)
      end
    end

    private

    # El stock ya se descontó cuando el cliente confirmó la compra (al crear
    # el pedido). Acá solo se marca la venta como realizada y se avisa.
    def confirmar_venta(estado_anterior)
      if @order.update(status: "confirmed")
        @order.log_event!("estado_cambiado", "De #{estado_anterior} a confirmed")
        mail_ok = MailerDeliveryService.deliver(OrderMailer.sale_completed(@order))
        @order.log_event!("mail_cliente", "Venta confirmada: #{mail_ok ? "enviado correctamente" : "fallo el envio"}")
        redirect_to admin_order_path(@order), notice: "Estado actualizado y se avisó al cliente que la venta se realizó."
      else
        redirect_to admin_order_path(@order), alert: @order.errors.full_messages.to_sentence
      end
    end

    def cancelar_y_reponer_stock(estado_anterior)
      @order.cancelar_y_reponer_stock!("cancelado por el vendedor")
      mail_ok = MailerDeliveryService.deliver(OrderMailer.order_cancelled_customer(@order, por_el_taller: true))
      @order.log_event!("mail_cliente", "Cancelación: #{mail_ok ? "enviado correctamente" : "fallo el envio"}")
      redirect_to admin_order_path(@order), notice: "Pedido anulado: stock repuesto y se avisó al cliente por mail."
    rescue ActiveRecord::RecordInvalid => e
      redirect_to admin_order_path(@order), alert: e.record.errors.full_messages.to_sentence
    end

    def actualizar_estado(estado_anterior)
      if @order.update(status_params)
        @order.log_event!("estado_cambiado", "De #{estado_anterior} a #{@order.status}") if @order.status != estado_anterior
        redirect_to admin_order_path(@order), notice: "Estado actualizado."
      else
        redirect_to admin_order_path(@order), alert: @order.errors.full_messages.to_sentence
      end
    end

    def set_order
      @order = Order.find(params[:id])
    end

    def status_params
      params.require(:order).permit(:status)
    end
  end
end
