# frozen_string_literal: true

class OrderEvent < ApplicationRecord
  belongs_to :order

  TYPES = %w[creado stock_descontado stock_restituido factura_generada mail_cliente mail_admin estado_cambiado].freeze

  validates :event_type, inclusion: { in: TYPES }

  def label
    {
      "creado" => "Pedido creado",
      "stock_descontado" => "Stock descontado",
      "stock_restituido" => "Stock repuesto",
      "factura_generada" => "Factura generada",
      "mail_cliente" => "Mail al cliente",
      "mail_admin" => "Mail al administrador",
      "estado_cambiado" => "Cambio de estado"
    }.fetch(event_type, event_type)
  end
end
