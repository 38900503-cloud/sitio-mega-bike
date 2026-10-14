# frozen_string_literal: true

class PagesController < ApplicationController
  SERVICES = [
    { name: "Service basico", description: "Ajuste general de frenos, cambios y engrase de cadena.", price: 40000 },
    { name: "Cambio de cubiertas", description: "Reemplazo de cubiertas y camaras, incluye balanceo.", price: 16000 },
    { name: "Ajuste de frenos", description: "Regulacion y centrado de frenos a disco o v-brake.", price: 12000 },
    { name: "Cambio de cadena y piñoneria", description: "Reemplazo de cadena, piñon y/o platos desgastados.", price: 35000 },
    { name: "Centrado de ruedas", description: "Tensado de rayos y centrado en el aro.", price: 24000 },
    { name: "Armado de bicicleta nueva", description: "Armado completo de bicicletas que llegan en caja.", price: 48000 }
  ].freeze

  def home
    @featured_products = Product.available.includes(:brand, :category).limit(6)
  end

  def about; end

  def services
    @services = SERVICES
  end

  def contact; end

  def send_contact
    name = params[:name].to_s.strip
    email = params[:email].to_s.strip
    message = params[:message].to_s.strip

    if name.length < 2 || name.length > 120 || !email.match?(URI::MailTo::EMAIL_REGEXP) || message.length < 5 || message.length > 2000
      flash.now[:alert] = "Completa un nombre valido, un email valido y un mensaje de entre 5 y 2000 caracteres."
      render :contact, status: :unprocessable_entity
      return
    end

    MailerDeliveryService.deliver(OwnerMailer.contact_message(name, email, message))
    redirect_to contact_path, notice: "Gracias! Recibimos tu mensaje y te vamos a responder a la brevedad."
  end
end
