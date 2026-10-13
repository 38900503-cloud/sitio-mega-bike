# frozen_string_literal: true

class User < ApplicationRecord
  has_secure_password

  enum role: { customer: 0, admin: 1 }

  has_many :orders, dependent: :destroy
  has_many :custom_quotes, dependent: :nullify
  has_many :appointments, dependent: :nullify

  before_validation :normalize_email

  validates :name, presence: true
  validates :name, length: { in: 2..120 }
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 6 }, if: -> { password.present? }

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end
end
