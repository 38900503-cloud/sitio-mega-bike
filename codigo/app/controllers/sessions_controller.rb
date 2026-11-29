# frozen_string_literal: true

class SessionsController < ApplicationController
  def new; end

  def create
    email = params[:email].to_s.downcase.strip
    user = User.where("lower(email) = ?", email).first

    if user&.authenticate(params[:password].to_s)
      if user.confirmed?
        session[:user_id] = user.id
        load_user_cart!(user) unless user.admin?
        redirect_to root_path, notice: "Bienvenida/o, #{user.name}!"
      else
        flash.now[:alert] = "Todavía no confirmaste tu cuenta. Revisá el mail que te mandamos al registrarte."
        render :new, status: :unprocessable_entity
      end
    else
      flash.now[:alert] = "Email o contraseña incorrectos."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    persist_cart_to_user!
    reset_session
    redirect_to root_path, notice: "Sesión cerrada."
  end

  private

  # El carrito del visitante (si había algo cargado antes de loguearse) se
  # descarta: al loguearse se pasa a usar únicamente el carrito guardado de
  # esa cuenta, para que no se mezcle con lo que haya elegido como invitado.
  def load_user_cart!(user)
    saved_cart = begin
      JSON.parse(user.cart_data.presence || "{}")
    rescue JSON::ParserError
      {}
    end

    session[:cart] = saved_cart
  end
end
