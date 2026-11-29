# frozen_string_literal: true

class AppointmentsController < ApplicationController
  before_action :block_admin_actions, only: :create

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

  private

  def find_existing_appointment(appointment)
    scope = Appointment.where("preferred_date >= ?", Date.current)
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

