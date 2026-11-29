# frozen_string_literal: true

class Appointment < ApplicationRecord
  belongs_to :user, optional: true

  PHONE_FORMAT = /\A[\d\s()+-]{6,25}\z/.freeze

  SERVICE_TYPES = ["Service basico", "Frenos", "Cambios", "Ruedas", "Armado", "Otro"].freeze

  validates :full_name, :email, :service_type, :preferred_date, :preferred_time, presence: true
  validates :email, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :full_name, length: { in: 2..120 }
  validates :service_type, inclusion: { in: SERVICE_TYPES }
  validates :phone, format: { with: PHONE_FORMAT, message: "no es un teléfono válido" }, allow_blank: true
  validates :notes, length: { maximum: 1000 }, allow_blank: true
  validates :preferred_time, uniqueness: { scope: :preferred_date, message: "ya está reservado ese día, elegí otro horario" }
  validate :preferred_date_is_valid

  validate :preferred_time_is_allowed

  def self.allowed_time_options
    morning_slots + afternoon_slots
  end

  def self.morning_slots
    build_slots_minutes((8 * 60) + 30, (13 * 60) + 30, step_minutes: 30)
  end

  def self.afternoon_slots
    build_slots_minutes(16 * 60, 19 * 60, step_minutes: 30)
  end

  def self.build_slots_minutes(start_minutes, end_minutes, step_minutes:)
    start_minutes = start_minutes.to_i
    end_minutes = end_minutes.to_i
    step_minutes = step_minutes.to_i
    return [] if step_minutes <= 0
    return [] if start_minutes <= 0 || end_minutes <= 0
    return [] if start_minutes > end_minutes

    slots = []
    m = start_minutes
    while m <= end_minutes
      hh = (m / 60).to_s.rjust(2, "0")
      mm = (m % 60).to_s.rjust(2, "0")
      slots << "#{hh}:#{mm}"
      m += step_minutes
    end
    slots
  end

  private

  def preferred_time_is_allowed
    return if preferred_time.blank?

    normalized = preferred_time.to_s.strip
    return if self.class.allowed_time_options.include?(normalized)

    errors.add(:preferred_time, "debe estar entre 08:30-13:30 o 16:00-19:00")
  end

  def preferred_date_is_valid
    return if preferred_date.blank?

    if preferred_date < Date.current
      errors.add(:preferred_date, "no puede ser anterior a hoy")
    elsif preferred_date == Date.current && slot_already_passed?
      errors.add(:preferred_time, "ya paso para el dia de hoy, elegi otro horario")
    end
  end

  def slot_already_passed?
    return false if preferred_time.blank?
    return false unless preferred_time.to_s.match?(/\A\d{2}:\d{2}\z/)

    hour, minute = preferred_time.to_s.split(":").map(&:to_i)
    Time.zone.local(preferred_date.year, preferred_date.month, preferred_date.day, hour, minute) <= Time.zone.now
  end
end
