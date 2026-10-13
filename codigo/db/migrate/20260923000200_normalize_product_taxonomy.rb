class NormalizeProductTaxonomy < ActiveRecord::Migration[7.1]
  def up
    create_table :brands do |t|
      t.string :name, null: false
      t.timestamps
    end
    add_index :brands, :name, unique: true

    create_table :categories do |t|
      t.string :name, null: false
      t.timestamps
    end
    add_index :categories, :name, unique: true

    add_reference :products, :brand, foreign_key: true
    add_reference :products, :category, foreign_key: true

    execute <<~SQL
      INSERT INTO brands (name, created_at, updated_at)
      SELECT DISTINCT brand, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP FROM products
      WHERE brand IS NOT NULL AND trim(brand) <> ''
    SQL
    execute <<~SQL
      INSERT INTO categories (name, created_at, updated_at)
      SELECT DISTINCT category, CURRENT_TIMESTAMP, CURRENT_TIMESTAMP FROM products
      WHERE category IS NOT NULL AND trim(category) <> ''
    SQL
    execute "UPDATE products SET brand_id = (SELECT id FROM brands WHERE brands.name = products.brand) WHERE brand IS NOT NULL"
    execute "UPDATE products SET category_id = (SELECT id FROM categories WHERE categories.name = products.category) WHERE category IS NOT NULL"
  end

  def down
    remove_reference :products, :category, foreign_key: true
    remove_reference :products, :brand, foreign_key: true
    drop_table :categories
    drop_table :brands
  end
end
