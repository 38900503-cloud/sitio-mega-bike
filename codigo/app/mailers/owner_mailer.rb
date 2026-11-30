# frozen_string_literal: true

class OwnerMailer < ApplicationMailer
  ADMIN_EMAILS = (ENV["ADMIN_EMAILS"] || ENV["MEGABIKE_OWNER_EMAIL"] || "ayleenmaliandi@gmail.com")

  def appointment_request(appointment)
    @appointment = appointment
    recipients = ADMIN_EMAILS.split(/,\s*/).reject(&:blank?)
    mail(to: recipients, subject: "Nuevo turno de servicio - Mega Bike")
  end

  def appointment_confirmation(appointment)
    @appointment = appointment
    mail(to: @appointment.email, subject: "Confirmacion de turno - Mega Bike")
  end

  def appointment_cancelled_admin(appointment)
    @appointment = appointment
    recipients = ADMIN_EMAILS.split(/,\s*/).reject(&:blank?)
    mail(to: recipients, subject: "Turno cancelado - Mega Bike")
  end

  def appointment_cancelled_customer(appointment)
    @appointment = appointment
    mail(to: @appointment.email, subject: "Tu turno fue cancelado - Mega Bike")
  end

  def custom_quote_request(custom_quote)
    @custom_quote = custom_quote
    recipients = ADMIN_EMAILS.split(/,\s*/).reject(&:blank?)
    mail(to: recipients, subject: "Nueva solicitud de bici personalizada - Mega Bike")
  end

  def custom_quote_confirmation(custom_quote)
    @custom_quote = custom_quote
    mail(to: @custom_quote.email, subject: "Recibimos tu pedido - Mega Bike")
  end

  def product_out_of_stock(product)
    @product = product
    recipients = ADMIN_EMAILS.split(/,\s*/).reject(&:blank?)
    mail(to: recipients, subject: "Sin stock: #{@product.name} - Mega Bike")
  end

  def contact_message(name, email, message)
    @sender_name = name
    @sender_email = email
    @message = message
    recipients = ADMIN_EMAILS.split(/,\s*/).reject(&:blank?)
    mail(to: recipients, reply_to: email, subject: "Nuevo mensaje de contacto - Mega Bike")
  end
end
