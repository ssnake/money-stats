# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.0].define(version: 2026_02_17_121540) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "bank_integrations", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.string "provider", null: false
    t.string "api_token", null: false
    t.datetime "last_synced_at"
    t.string "account_id"
    t.jsonb "metadata", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id", "provider"], name: "index_bank_integrations_on_user_id_and_provider", unique: true
    t.index ["user_id"], name: "index_bank_integrations_on_user_id"
  end

  create_table "bank_transactions", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "bank_integration_id", null: false
    t.string "external_id", null: false
    t.integer "amount_cents", null: false
    t.string "currency_code"
    t.integer "mcc"
    t.string "description"
    t.datetime "occurred_at", null: false
    t.string "direction"
    t.integer "balance_cents"
    t.jsonb "raw_data", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["bank_integration_id", "external_id"], name: "index_bank_transactions_on_bank_integration_id_and_external_id", unique: true
    t.index ["bank_integration_id"], name: "index_bank_transactions_on_bank_integration_id"
    t.index ["occurred_at"], name: "index_bank_transactions_on_occurred_at"
    t.index ["user_id"], name: "index_bank_transactions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "reset_password_token"
    t.datetime "reset_password_sent_at"
    t.datetime "remember_created_at"
    t.string "provider"
    t.string "uid"
    t.string "name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["provider", "uid"], name: "index_users_on_provider_and_uid", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
  end

  add_foreign_key "bank_integrations", "users"
  add_foreign_key "bank_transactions", "bank_integrations"
  add_foreign_key "bank_transactions", "users"
end
