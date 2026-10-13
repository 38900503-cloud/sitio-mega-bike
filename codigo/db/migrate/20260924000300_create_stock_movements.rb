class CreateStockMovements < ActiveRecord::Migration[7.1]
  def change
    create_table :stock_movements do |t|
      t.references :product, null: false, foreign_key: true
      t.references :user, foreign_key: true
      t.string :movement_type, null: false
      t.integer :quantity, null: false
      t.string :reason, null: false
      t.timestamps
    end
    add_index :stock_movements, :movement_type
  end
end
