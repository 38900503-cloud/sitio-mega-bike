# frozen_string_literal: true

class CustomQuote < ApplicationRecord
  belongs_to :user, optional: true

  PHONE_FORMAT = /\A[\d\s()+-]{6,25}\z/.freeze

  BIKE_TYPES = ["Urbana", "MTB", "Ruta", "Plegable", "Electrica"].freeze
  FRAME_SIZES = ["S", "M", "L", "XL"].freeze
  BRAKES_OPTIONS = ["V-Brake", "Disco mecanico", "Disco hidraulico"].freeze
  GEARS_OPTIONS = ["Sin cambios", "1x", "2x", "3x"].freeze
  BUDGET_RANGES = ["Economico", "Intermedio", "Premium"].freeze

  validates :full_name, :email, :phone, :bike_type, :budget_range, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :full_name, length: { in: 2..120 }
  validates :phone, format: { with: PHONE_FORMAT, message: "no es un teléfono válido" }, allow_blank: true
  validates :color, length: { maximum: 60 }, allow_blank: true
  validates :extra_notes, length: { maximum: 2000 }, allow_blank: true
  validates :bike_type, inclusion: { in: BIKE_TYPES }
  validates :frame_size, inclusion: { in: FRAME_SIZES }, allow_blank: true
  validates :brakes, inclusion: { in: BRAKES_OPTIONS }, allow_blank: true
  validates :gears, inclusion: { in: GEARS_OPTIONS }, allow_blank: true
  validates :budget_range, inclusion: { in: BUDGET_RANGES }
  validate :components_match_bike_type

  private

  INCOMPATIBLE_BRAKES = { "Plegable" => ["Disco hidraulico"] }.freeze
  INCOMPATIBLE_GEARS = { "Plegable" => ["3x"], "Electrica" => ["Sin cambios"] }.freeze

  def components_match_bike_type
    if INCOMPATIBLE_BRAKES[bike_type]&.include?(brakes)
      errors.add(:brakes, "no es compatible con una bici #{bike_type.downcase}")
    end

    if INCOMPATIBLE_GEARS[bike_type]&.include?(gears)
      errors.add(:gears, "no es compatible con una bici #{bike_type.downcase}")
    end
  end
end
