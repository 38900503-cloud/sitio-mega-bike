# frozen_string_literal: true

class StockMovement < ApplicationRecord
  belongs_to :product
  belongs_to :user, optional: true
  belongs_to :supplier, optional: true

  TYPES = %w[ingreso egreso].freeze

  VOUCHER_TYPES = [
    "Factura A", "Factura B", "Factura C",
    "Remito", "Nota de crédito", "Nota de débito",
    "Ajuste manual", "Venta online"
  ].freeze

  VOUCHER_TYPES_CON_NUMERO = ["Factura A", "Factura B", "Factura C", "Nota de crédito", "Nota de débito"].freeze

  VOUCHER_TYPES_SIN_PROVEEDOR = ["Ajuste manual", "Venta online"].freeze

  VOUCHER_TYPES_DEVOLUCION_A_PROVEEDOR = ["Nota de crédito", "Nota de débito"].freeze

  VOUCHER_NUMBER_FORMAT = /\A\d{4}-\d{8}\z/.freeze

  validates :movement_type, inclusion: { in: TYPES }
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :voucher_type, inclusion: { in: VOUCHER_TYPES }
  validates :voucher_number, presence: true, if: -> { VOUCHER_TYPES_CON_NUMERO.include?(voucher_type) }
  validates :voucher_number, format: { with: VOUCHER_NUMBER_FORMAT, message: "debe tener el formato 0001-00012345" }, allow_blank: true
  validates :reason, length: { maximum: 300 }, allow_blank: true
  validates :supplier, presence: true, if: :requiere_proveedor?
  validate :stock_suficiente, if: -> { movement_type == "egreso" && product.present? && quantity.present? }

  after_create :apply_to_stock

  def supplier_name
    supplier&.name
  end

  def supplier_name=(value)
    value = value.to_s.strip
    self.supplier = value.blank? ? nil : (Supplier.where("lower(name) = ?", value.downcase).first || Supplier.create!(name: value))
  end

  private

  def requiere_proveedor?
    return true if movement_type == "ingreso" && !VOUCHER_TYPES_SIN_PROVEEDOR.include?(voucher_type)
    return true if movement_type == "egreso" && VOUCHER_TYPES_DEVOLUCION_A_PROVEEDOR.include?(voucher_type)

    false
  end

  def stock_suficiente
    errors.add(:quantity, "supera el stock disponible") if quantity > product.stock
  end

  def apply_to_stock
    delta = movement_type == "ingreso" ? quantity : -quantity
    # update! (no increment!) a propósito: increment! actualiza la base
    # directo y se salta los callbacks del modelo, incluido el aviso de
    # "se quedó sin stock".
    product.update!(stock: product.stock + delta)
  end
end
