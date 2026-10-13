class FinalizeProductTaxonomyNormalization < ActiveRecord::Migration[7.1]
  def up
    change_column_null :products, :brand_id, false
    change_column_null :products, :category_id, false
    remove_column :products, :brand, :string
    remove_column :products, :category, :string
  end

  def down
    add_column :products, :brand, :string
    add_column :products, :category, :string
    add_index :products, :brand
    add_index :products, :category

    execute "UPDATE products SET brand = (SELECT name FROM brands WHERE brands.id = products.brand_id)"
    execute "UPDATE products SET category = (SELECT name FROM categories WHERE categories.id = products.category_id)"

    change_column_null :products, :brand_id, true
    change_column_null :products, :category_id, true
  end
end
