class AddCartDataToUsers < ActiveRecord::Migration[7.1]
  def change
    add_column :users, :cart_data, :text
  end
end
