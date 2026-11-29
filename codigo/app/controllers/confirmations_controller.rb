# frozen_string_literal: true

class ConfirmationsController < ApplicationController
  def show
    user = User.find_signed!(params[:token], purpose: :email_confirmation)
    user.update!(confirmed_at: Time.current)
    redirect_to login_path, notice: "Listo! Tu cuenta quedó confirmada, ya podés ingresar."
  rescue ActiveSupport::MessageVerifier::InvalidSignature
    redirect_to login_path, alert: "El link de confirmación es inválido o venció."
  end
end
