# frozen_string_literal: true

class Product < ApplicationRecord
  belongs_to :brand
  belongs_to :category
  has_many :stock_movements, dependent: :destroy
  scope :available, -> { where(active: true).where("stock > 0") }

  validates :name, presence: true, length: { in: 2..120 }
  validates :description, length: { maximum: 2000 }, allow_blank: true
  validates :price, numericality: { greater_than: 0 }
  validates :stock, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validates :image_url, format: { with: URI::DEFAULT_PARSER.make_regexp(%w[http https]), message: "debe ser una URL válida" }, allow_blank: true

  after_update :notificar_sin_stock, if: -> { saved_change_to_stock? && stock.zero? }

  # Oferta de la semana: los productos destacados de la home tienen 10% OFF.
  # El precio con descuento se usa en todo el sitio (catálogo, detalle,
  # carrito, checkout y el precio que queda guardado en el pedido).
  DESCUENTO_DESTACADOS = 10
  CANTIDAD_DESTACADOS = 6

  def self.destacados
    available.order(:id).limit(CANTIDAD_DESTACADOS)
  end

  def en_oferta?
    @en_oferta = Product.destacados.pluck(:id).include?(id) if @en_oferta.nil?
    @en_oferta
  end

  def precio_final
    return price unless en_oferta?

    (price * (100 - DESCUENTO_DESTACADOS) / 100).round
  end

  def image_url?
    image_url.to_s.strip != ""
  end

  private

  def notificar_sin_stock
    MailerDeliveryService.deliver(OwnerMailer.product_out_of_stock(self))
  end
end
