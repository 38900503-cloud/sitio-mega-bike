# frozen_string_literal: true

require "resolv"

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
  validate :email_domain_recibe_correo, if: -> { email.present? && email.match?(URI::MailTo::EMAIL_REGEXP) }
  validate :email_no_es_typo_de_dominio_conocido, if: -> { email.present? && email.match?(URI::MailTo::EMAIL_REGEXP) }

  DOMINIOS_CONOCIDOS = %w[
    gmail.com hotmail.com outlook.com yahoo.com yahoo.com.ar
    live.com icloud.com hotmail.com.ar outlook.com.ar
  ].freeze

  def confirmed?
    confirmed_at.present?
  end

  private

  def normalize_email
    self.email = email.to_s.strip.downcase
  end

  # No manda ningún mail: solo consulta si el dominio (gmail.com, hotmail.com, etc.)
  # tiene configurado un servidor de correo (registro MX) antes de aceptar el alta.
  # Así se detecta en el momento un dominio inventado o mal tipeado.
  # Herramienta: Resolv::DNS, de la biblioteca estándar de Ruby (no hace falta ninguna gema).
  def email_domain_recibe_correo
    domain = email.to_s.split("@").last
    return if domain.blank?

    tiene_mx = Resolv::DNS.open do |dns|
      dns.timeouts = 3
      dns.getresources(domain, Resolv::DNS::Resource::IN::MX).any?
    end

    errors.add(:email, "el dominio no tiene un servidor de correo configurado") unless tiene_mx
  rescue Resolv::ResolvError, Resolv::ResolvTimeout, Errno::ECONNREFUSED, SocketError
    # Si no se pudo consultar (sin internet, DNS caído), no bloqueamos el alta:
    # es un chequeo adicional, no una dependencia dura del sitio.
    true
  end

  # El dominio puede existir de verdad (hasta "gmailio.com" tiene su propio
  # servidor de correo) y aun así no ser el que el usuario quiso escribir.
  # Si está a 1 o 2 letras de un dominio conocido pero no es exactamente ese,
  # lo rechazamos y sugerimos cuál puede haber querido poner.
  def email_no_es_typo_de_dominio_conocido
    domain = email.to_s.split("@").last.to_s.downcase
    return if domain.blank? || DOMINIOS_CONOCIDOS.include?(domain)

    parecido = DOMINIOS_CONOCIDOS.find { |d| distancia_levenshtein(domain, d) <= 2 }
    errors.add(:email, "no existe, ¿quisiste decir @#{parecido}?") if parecido
  end

  def distancia_levenshtein(a, b)
    costos = (0..b.length).to_a
    a.each_char.with_index do |ca, i|
      costos[0] = i + 1
      esquina = i
      b.each_char.with_index do |cb, j|
        actual = costos[j + 1]
        costos[j + 1] = ca == cb ? esquina : [costos[j], costos[j + 1], esquina].min + 1
        esquina = actual
      end
    end
    costos.last
  end
end
