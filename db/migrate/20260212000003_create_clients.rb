# frozen_string_literal: true

class CreateClients < ActiveRecord::Migration[7.0]
  def change
    create_table :clients do |t|
      t.string :name, null: false
      t.string :organization_id, null: false
      t.boolean :active, default: true, null: false
      t.string :email
      t.text :notes

      t.timestamps
    end

    add_index :clients, :organization_id
    add_index :clients, :active
    add_index :clients, :email
  end
end