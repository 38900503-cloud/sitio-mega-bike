class AddUserToCustomQuotesAndAppointments < ActiveRecord::Migration[7.1]
  def change
    add_reference :custom_quotes, :user, foreign_key: true
    add_reference :appointments, :user, foreign_key: true
  end
end
