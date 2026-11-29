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

  def image_url?
    image_url.to_s.strip != ""
  end

  private

  def notificar_sin_stock
    MailerDeliveryService.deliver(OwnerMailer.product_out_of_stock(self))
  end
end
