class AllowNullReasonOnStockMovements < ActiveRecord::Migration[7.1]
  def change
    change_column_null :stock_movements, :reason, true
  end
end
