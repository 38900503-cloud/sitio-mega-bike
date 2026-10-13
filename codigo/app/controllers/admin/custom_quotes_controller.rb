# frozen_string_literal: true

module Admin
  class CustomQuotesController < ApplicationController
    before_action :require_admin
    before_action :set_custom_quote, only: :show

    def index
      @custom_quotes = CustomQuote.includes(:user).order(created_at: :desc)
    end

    def show; end

    private

    def set_custom_quote
      @custom_quote = CustomQuote.find(params[:id])
    end
  end
end
