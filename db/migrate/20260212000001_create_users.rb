# frozen_string_literal: true

class CreateUsers < ActiveRecord::Migration[7.0]
  def change
    create_table :users do |t|
      t.string :email, null: false
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :password_digest, null: false
      t.boolean :active, default: true, null: false
      t.string :role, default: 'customer', null: false
      t.text :bio
      t.string :phone
      t.string :city
      t.string :country

      t.timestamps
    end

    add_index :users, :email, unique: true
    add_index :users, :active
    add_index :users, :role
    add_index :users, :created_at
  end
end