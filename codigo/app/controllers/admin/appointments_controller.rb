# frozen_string_literal: true

module Admin
  class AppointmentsController < ApplicationController
    before_action :require_admin
    before_action :set_appointment, only: %i[show cancel]

    def index
      @appointments = Appointment.includes(:user).order(preferred_date: :desc, preferred_time: :desc)
    end

    def show; end

    # El dueño cancela un turno y se le avisa al cliente por mail.
    def cancel
      unless @appointment.cancelable?
        redirect_to admin_appointment_path(@appointment), alert: "Ese turno ya no se puede cancelar."
        return
      end

      @appointment.cancelar!("taller")
      MailerDeliveryService.deliver(OwnerMailer.appointment_cancelled_customer(@appointment))
      redirect_to admin_appointment_path(@appointment), notice: "Turno cancelado. Se le avisó al cliente por mail."
    end

    private

    def set_appointment
      @appointment = Appointment.find(params[:id])
    end
  end
end
