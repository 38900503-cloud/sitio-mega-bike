# frozen_string_literal: true

module Admin
  class AppointmentsController < ApplicationController
    before_action :require_admin
    before_action :set_appointment, only: :show

    def index
      @appointments = Appointment.includes(:user).order(preferred_date: :desc, preferred_time: :desc)
    end

    def show; end

    private

    def set_appointment
      @appointment = Appointment.find(params[:id])
    end
  end
end
