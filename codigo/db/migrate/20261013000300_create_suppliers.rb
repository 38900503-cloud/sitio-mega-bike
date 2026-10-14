class CreateSuppliers < ActiveRecord::Migration[7.1]
  def change
    create_table :suppliers do |t|
      t.string :name, null: false
      t.timestamps
    end
    add_index :suppliers, :name, unique: true

    add_reference :stock_movements, :supplier, foreign_key: true
  end
end
