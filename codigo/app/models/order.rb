# frozen_string_literal: true

class Order < ApplicationRecord
  belongs_to :user, optional: true
  has_many :order_items, dependent: :destroy
  has_many :order_events, dependent: :destroy

  PHONE_FORMAT = /\A[\d\s()+-]{6,25}\z/.freeze

  validates :customer_name, :customer_email, :customer_phone, presence: true
  validates :customer_email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :customer_name, length: { in: 2..120 }
  validates :customer_phone, format: { with: PHONE_FORMAT, message: "no es un teléfono válido" }, allow_blank: true
  validates :delivery_notes, length: { maximum: 500 }, allow_blank: true
  validates :status, inclusion: { in: %w[pending confirmed cancelled] }
  validate :no_retroceder_a_pendiente, on: :update
  before_validation :copy_user_details

  INVOICE_TYPE = "Factura C"
  INVOICE_PUNTO_VENTA = "0001"

  def total
    order_items.sum { |i| i.quantity * i.unit_price }
  end

  def invoice_type
    INVOICE_TYPE
  end

  def invoice_number
    "#{INVOICE_PUNTO_VENTA}-#{id.to_s.rjust(8, "0")}"
  end

  def customer_display_name
    customer_name.presence || user&.name
  end

  def customer_display_email
    customer_email.presence || user&.email
  end

  def log_event!(event_type, detail = nil)
    order_events.create!(event_type: event_type, detail: detail)
  end

  def cancelar_y_reponer_stock!(motivo)
    estado_anterior = status
    transaction do
      update!(status: "cancelled")
      order_items.each do |order_item|
        StockMovement.create!(
          product: order_item.product,
          movement_type: "ingreso",
          quantity: order_item.quantity,
          voucher_type: "Ajuste manual",
          reason: "Cancelación de pedido ##{id} (#{motivo})"
        )
      end
      log_event!("stock_restituido", order_items.map { |oi| "#{oi.product.name} x#{oi.quantity}" }.join(", "))
      log_event!("estado_cambiado", "De #{estado_anterior} a cancelled")
    end
  end

  private

  def no_retroceder_a_pendiente
    if status_was == "confirmed" && status == "pending"
      errors.add(:status, "no puede volver a pendiente una vez confirmado")
    end
  end

  def copy_user_details
    self.customer_name = user.name if customer_name.blank? && user.present?
    self.customer_email = user.email if customer_email.blank? && user.present?
  end
end
