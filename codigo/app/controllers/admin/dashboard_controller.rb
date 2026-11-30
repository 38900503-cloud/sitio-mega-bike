# frozen_string_literal: true

module Admin
  class DashboardController < ApplicationController
    before_action :require_admin

    def index
      @orders_today = Order.where("created_at >= ?", Time.zone.now.beginning_of_day).count
      @orders_total = Order.count
      @orders_pending = Order.where(status: "pending").count
      @products_active = Product.where(active: true).count
      @products_low_stock = Product.where(active: true).where("stock <= 3").count
      @appointments_pending = Appointment.activos.where("preferred_date >= ?", Date.current).count
    end
  end
end
