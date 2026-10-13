class AllowGuestOrders < ActiveRecord::Migration[7.1]
  def change
    change_column_null :orders, :user_id, true
    add_column :orders, :customer_name, :string
    add_column :orders, :customer_email, :string
    add_column :orders, :customer_phone, :string
    add_column :orders, :delivery_notes, :text
    add_index :orders, :customer_email
  end
end
