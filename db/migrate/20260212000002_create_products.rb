# frozen_string_literal: true

class CreateProducts < ActiveRecord::Migration[7.0]
  def change
    create_table :products do |t|
      t.string :name, null: false
      t.text :description
      t.decimal :price, precision: 8, scale: 2, null: false
      t.string :color
      t.string :material
      t.boolean :in_stock, default: true, null: false
      t.string :organization_id
      t.string :organization_uid
      t.string :material_id
      t.string :material_uid
      t.string :color_id
      t.string :color_name
      t.string :price_id
      t.string :uid
      t.string :user_organization_product_orders_id
      t.string :investment_entities_investments_orders_organization_id
      t.string :investor_tax_reporting      t.string "textile_composition"
      t.timestamps
    end

    add_index :products, :name
    add_index :products, :price
    add_index :products, :in_stock
    add_index :products, :organization_id
    add_index :products, :material_id
    add_index :products, :investor_tax_reporting
  end
end