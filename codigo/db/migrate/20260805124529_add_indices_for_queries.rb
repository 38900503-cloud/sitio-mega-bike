# frozen_string_literal: true

class AddIndicesForQueries < ActiveRecord::Migration[7.1]
  def change
    add_index :orders, :status
    add_index :appointments, :preferred_date
  end
end
