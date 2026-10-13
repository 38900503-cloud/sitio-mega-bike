# frozen_string_literal: true

class OrderMailer < ApplicationMailer
  ADMIN_EMAILS = (ENV["ADMIN_EMAILS"] || ENV["MEGABIKE_OWNER_EMAIL"] || "ayleenmaliandi@gmail.com")

  def order_request(order)
    @order = order
    recipients = ADMIN_EMAILS.split(/,\s*/).reject(&:blank?)
    mail(to: recipients, subject: "Nueva compra - Mega Bike")
  end

  def order_confirmation(order)
    @order = order
    mail(to: @order.customer_display_email, subject: "Confirmacion de compra - Mega Bike")
  end
end
