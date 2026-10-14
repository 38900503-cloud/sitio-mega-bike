class AddVoucherToStockMovements < ActiveRecord::Migration[7.1]
  def change
    add_column :stock_movements, :voucher_type, :string
    add_column :stock_movements, :voucher_number, :string
    add_index :stock_movements, :voucher_type
  end
end
