# frozen_string_literal: true

class CustomQuote < ApplicationRecord
  belongs_to :user, optional: true

  validates :full_name, :email, :phone, :bike_type, :budget_range, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :full_name, length: { in: 2..120 }
  validates :extra_notes, length: { maximum: 2000 }, allow_blank: true
end
