# frozen_string_literal: true

class AppointmentsController < ApplicationController
  before_action :block_admin_actions, only: :create
  before_action :require_login, only: :cancel

  def new
    @appointment = Appointment.new
  end

  def create
    @appointment = Appointment.new(appointment_params)
    if logged_in?
      @appointment.user = current_user
      @appointment.full_name = current_user.name if @appointment.full_name.blank?
      @appointment.email = current_user.email if @appointment.email.blank?
    end

    if params[:confirm_duplicate] != "1"
      @duplicate_appointment = find_existing_appointment(@appointment)
      if @duplicate_appointment
        render :new, status: :unprocessable_entity
        return
      end
    end

    if @appointment.save
      AppointmentNotifier.notify(@appointment)
      redirect_to root_path, notice: "Listo! Te agendamos el turno y te enviamos el detalle por email."
    else
      render :new, status: :unprocessable_entity
    end
  end

  # El cliente cancela uno de sus turnos (solo los propios y si todavía no pasó).
  def cancel
    appointment = current_user.appointments.find(params[:id])

    unless appointment.cancelable?
      redirect_to orders_path, alert: "Ese turno ya no se puede cancelar."
      return
    end

    appointment.cancelar!("cliente")
    MailerDeliveryService.deliver(OwnerMailer.appointment_cancelled_admin(appointment))
    MailerDeliveryService.deliver(OwnerMailer.appointment_cancelled_customer(appointment))
    redirect_to orders_path, notice: "Tu turno del #{appointment.preferred_date.strftime('%d/%m/%Y')} a las #{appointment.preferred_time} fue cancelado."
  end

  private

  def find_existing_appointment(appointment)
    scope = Appointment.activos.where("preferred_date >= ?", Date.current)
    if appointment.user_id.present?
      scope = scope.where(user_id: appointment.user_id)
    else
      email = appointment.email.to_s.strip
      return nil if email.blank?
      scope = scope.where(user_id: nil).where("lower(email) = ?", email.downcase)
    end
    scope.order(:preferred_date, :preferred_time).first
  end

  def appointment_params
    params.require(:appointment).permit(:full_name, :email, :phone, :service_type, :preferred_date, :preferred_time, :notes)
  end
end

