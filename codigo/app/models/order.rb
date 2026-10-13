# frozen_string_literal: true

class Order < ApplicationRecord
  belongs_to :user, optional: true
  has_many :order_items, dependent: :destroy

  validates :customer_name, :customer_email, :customer_phone, presence: true
  validates :customer_email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :customer_name, length: { in: 2..120 }
  validates :status, inclusion: { in: %w[pending confirmed cancelled] }
  before_validation :copy_user_details

  def total
    order_items.sum { |i| i.quantity * i.unit_price }
  end

  def customer_display_name
    customer_name.presence || user&.name
  end

  def customer_display_email
    customer_email.presence || user&.email
  end

  private

  def copy_user_details
    self.customer_name = user.name if customer_name.blank? && user.present?
    self.customer_email = user.email if customer_email.blank? && user.present?
  end
end
