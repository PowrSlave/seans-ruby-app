# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the authoritative source for your database schema. If you need
# to create the application database on another system, you should be using
# db:schema:load, not running all the migrations from scratch. The latter is a
# flawed and unsustainable approach (the more migrations you'll amass, the
# slower it'll run and the greater likelihood for issues).
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema.define(version: 2026_02_12_000003) do

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "password_digest", null: false
    t.boolean "active", default: true, null: false
    t.string "role", default: "customer", null: false
    t.text "bio"
    t.string "phone"
    t.string "city"
    t.string "country"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_users_on_active"
    t.index ["created_at"], name: "index_users_on_created_at"
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["role"], name: "index_users_on_role"
  end

  create_table "products", force: :cascade do |t|
    t.string "name", null: false
    t.text "description"
    t.decimal "price", precision: 8, scale: 2, null: false
    t.string "color"
    t.string "material"
    t.boolean "in_stock", default: true, null: false
    t.string "organization_id"
    t.string "organization_uid"
    t.string "material_id"
    t.string "material_uid"
    t.string "color_id"
    t.string "color_name"
    t.string "price_id"
    t.string "uid"
    t.string "user_organization_product_orders_id"
    t.string "investment_entities_investments_orders_organization_id"
    t.string "investor_tax_reporting"
    t.string "textile_composition"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["in_stock"], name: "index_products_on_in_stock"
    t.index ["investor_tax_reporting"], name: "index_products_on_investor_tax_reporting"
    t.index ["textile_composition"], name: "index_products_on_textile_composition"
    t.index ["material_id"], name: "index_products_on_material_id"
    t.index ["name"], name: "index_products_on_name"
    t.index ["organization_id"], name: "index_products_on_organization_id"
    t.index ["price"], name: "index_products_on_price"
  end

  create_table "clients", force: :cascade do |t|
    t.string "name", null: false
    t.string "organization_id", null: false
    t.boolean "active", default: true, null: false
    t.string "email"
    t.text "notes"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active"], name: "index_clients_on_active"
    t.index ["email"], name: "index_clients_on_email"
    t.index ["organization_id"], name: "index_clients_on_organization_id"
  end

end