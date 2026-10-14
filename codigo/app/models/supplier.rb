# frozen_string_literal: true

class Supplier < ApplicationRecord
  has_many :stock_movements, dependent: :nullify

  validates :name, presence: true, uniqueness: { case_sensitive: false }, length: { in: 2..120 }

  before_validation { self.name = name.to_s.strip }
end
