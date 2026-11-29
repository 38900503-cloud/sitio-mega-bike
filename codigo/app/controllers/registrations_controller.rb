# frozen_string_literal: true

class RegistrationsController < ApplicationController
  def new
    @user = User.new
  end

  def create
    @user = User.new(user_params)
    @user.role = :customer

    if @user.save
      token = @user.signed_id(purpose: :email_confirmation, expires_in: 24.hours)
      MailerDeliveryService.deliver(UserMailer.confirmation_email(@user, token))
      redirect_to login_path, notice: "Cuenta creada. Te mandamos un mail para confirmarla antes de poder ingresar."
    else
      render :new, status: :unprocessable_entity
    end
  end

  private

  def user_params
    params.require(:user).permit(:name, :email, :password, :password_confirmation)
  end
end
