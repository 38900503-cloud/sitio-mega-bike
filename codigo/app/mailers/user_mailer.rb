# frozen_string_literal: true

class UserMailer < ApplicationMailer
  def password_reset(user, token)
    @user = user
    @reset_url = edit_password_reset_url(token)
    mail(to: @user.email, subject: "Recuperar contraseña - Mega Bike")
  end

  def confirmation_email(user, token)
    @user = user
    @confirm_url = confirm_email_url(token)
    mail(to: @user.email, subject: "Confirmá tu cuenta - Mega Bike")
  end
end
