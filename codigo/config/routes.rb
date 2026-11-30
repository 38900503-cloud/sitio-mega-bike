# frozen_string_literal: true

Rails.application.routes.draw do
  root "pages#home"

  # Temporary debug route: only mounted when EXPOSE_ERRORS_PUBLIC=1
  if ENV['EXPOSE_ERRORS_PUBLIC'] == '1'
    get "/__trigger_error", to: "debug#trigger"
    get "/__debug_status", to: "debug#status"
    get "/__diagnose", to: "debug#diagnose"
    get "/__send_test_email", to: "debug#send_test_email"
    get "/__test_email_webhook", to: "debug#test_email_webhook"
    get "/__send_password_reset", to: "debug#send_password_reset"
  end

  get "/nosotros", to: "pages#about"
  get "/servicios", to: "pages#services"
  get "/contacto", to: "pages#contact", as: :contact
  post "/contacto", to: "pages#send_contact"

  resources :products, only: %i[index show]

  resource :cart, only: %i[show] do
    post :add_item
    post :remove_item
    post :clear
  end

  resources :orders, only: %i[index new create show] do
    member do
      get :invoice
      patch :cancel
    end
  end

  resources :appointments, only: %i[new create] do
    member do
      patch :cancel
    end
  end
  resources :custom_quotes, only: %i[new create]

  get "/faq", to: "faq#index"

  get "/login", to: "sessions#new"
  post "/login", to: "sessions#create"
  delete "/logout", to: "sessions#destroy"

  get "/password/reset", to: "password_resets#new", as: :new_password_reset
  post "/password/reset", to: "password_resets#create", as: :password_resets
  get "/password/reset/:token", to: "password_resets#edit", as: :edit_password_reset
  patch "/password/reset/:token", to: "password_resets#update", as: :password_reset

  get "/registro", to: "registrations#new"
  post "/registro", to: "registrations#create"

  get "/confirmar/:token", to: "confirmations#show", as: :confirm_email

  namespace :admin do
    root to: "dashboard#index"
    resources :orders, only: %i[index show update]
    resources :brands, except: :show
    resources :categories, except: :show
    resources :products do
      resources :stock_movements, only: %i[index new create]
    end
    resources :appointments, only: %i[index show] do
      member do
        patch :cancel
      end
    end
    resources :custom_quotes, only: %i[index show]
  end

  # Letter Opener
  if Rails.env.development?
    mount LetterOpenerWeb::Engine, at: "/letter_opener"
  end
end
