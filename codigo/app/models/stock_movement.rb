# frozen_string_literal: true

class StockMovement < ApplicationRecord
  belongs_to :product
  belongs_to :user, optional: true

  TYPES = %w[ingreso egreso].freeze

  validates :movement_type, inclusion: { in: TYPES }
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :reason, presence: true, length: { in: 2..300 }
  validate :stock_suficiente, if: -> { movement_type == "egreso" && product.present? && quantity.present? }

  after_create :apply_to_stock

  private

  def stock_suficiente
    errors.add(:quantity, "supera el stock disponible") if quantity > product.stock
  end

  def apply_to_stock
    delta = movement_type == "ingreso" ? quantity : -quantity
    product.increment!(:stock, delta)
  end
end
