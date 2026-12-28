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

ActiveRecord::Schema[8.0].define(version: 2026_01_29_144232) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "companies", force: :cascade do |t|
    t.string "name"
    t.string "street"
    t.string "zipcode"
    t.string "country"
    t.bigint "role_id"
    t.boolean "approved", default: false
    t.datetime "approved_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["role_id"], name: "index_companies_on_role_id"
  end

  create_table "company_directories", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_company_directories_on_company_id"
  end

  create_table "directory_entries", force: :cascade do |t|
    t.bigint "company_directory_id", null: false
    t.bigint "target_company_id", null: false
    t.bigint "role_id", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_directory_id", "target_company_id"], name: "index_directory_entries_unique", unique: true
    t.index ["company_directory_id"], name: "index_directory_entries_on_company_directory_id"
    t.index ["role_id"], name: "index_directory_entries_on_role_id"
    t.index ["target_company_id"], name: "index_directory_entries_on_target_company_id"
  end

  create_table "directory_invitations", force: :cascade do |t|
    t.string "email"
    t.bigint "company_id", null: false
    t.bigint "role_id", null: false
    t.integer "status"
    t.string "token"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_directory_invitations_on_company_id"
    t.index ["role_id"], name: "index_directory_invitations_on_role_id"
  end

  create_table "invitations", force: :cascade do |t|
    t.string "email", null: false
    t.bigint "company_id", null: false
    t.string "token", null: false
    t.datetime "invited_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_invitations_on_company_id"
    t.index ["email", "company_id"], name: "index_invitations_on_email_and_company_id", unique: true
  end

  create_table "notifications", force: :cascade do |t|
    t.bigint "company_id", null: false
    t.bigint "palette_record_id", null: false
    t.string "message", null: false
    t.boolean "read", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_notifications_on_company_id"
    t.index ["palette_record_id"], name: "index_notifications_on_palette_record_id"
  end

  create_table "palette_record_validations", force: :cascade do |t|
    t.bigint "palette_record_id", null: false
    t.bigint "company_id", null: false
    t.bigint "role_id"
    t.bigint "user_id", null: false
    t.datetime "validated_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["company_id"], name: "index_palette_record_validations_on_company_id"
    t.index ["palette_record_id"], name: "index_palette_record_validations_on_palette_record_id"
    t.index ["role_id"], name: "index_palette_record_validations_on_role_id"
    t.index ["user_id"], name: "index_palette_record_validations_on_user_id"
  end

  create_table "palette_records", force: :cascade do |t|
    t.bigint "user_id", null: false
    t.bigint "shipper_id", null: false
    t.bigint "carrier_id", null: false
    t.bigint "recipient_id", null: false
    t.bigint "shipper_entry_id"
    t.bigint "carrier_entry_id"
    t.bigint "recipient_entry_id"
    t.bigint "company_id"
    t.integer "week"
    t.datetime "date"
    t.string "transport"
    t.string "loading_point"
    t.string "delivery_point"
    t.integer "loaded"
    t.integer "rendered"
    t.integer "delivered"
    t.integer "returned"
    t.string "comment"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "creator_company_id", null: false
    t.index ["carrier_id"], name: "index_palette_records_on_carrier_id"
    t.index ["company_id"], name: "index_palette_records_on_company_id"
    t.index ["creator_company_id"], name: "index_palette_records_on_creator_company_id"
    t.index ["recipient_id"], name: "index_palette_records_on_recipient_id"
    t.index ["shipper_id"], name: "index_palette_records_on_shipper_id"
    t.index ["user_id"], name: "index_palette_records_on_user_id"
  end

  create_table "roles", force: :cascade do |t|
    t.string "name"
    t.string "code"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
  end

  create_table "signup_requests", force: :cascade do |t|
    t.string "company_name", null: false
    t.string "admin_email", null: false
    t.text "message"
    t.integer "status", default: 0, null: false
    t.bigint "role_id"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["admin_email"], name: "index_signup_requests_on_admin_email", unique: true
    t.index ["role_id"], name: "index_signup_requests_on_role_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "password_digest", null: false
    t.string "first_name"
    t.string "last_name"
    t.string "phone"
    t.integer "function", default: 0
    t.boolean "admin", default: false
    t.bigint "company_id"
    t.boolean "super_admin", default: false, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "role", default: 0, null: false
    t.datetime "deleted_at"
    t.string "invite_token"
    t.datetime "invited_at"
    t.index ["company_id"], name: "index_users_on_company_id"
    t.index ["deleted_at"], name: "index_users_on_deleted_at"
  end

  add_foreign_key "companies", "roles"
  add_foreign_key "company_directories", "companies"
  add_foreign_key "directory_entries", "companies", column: "target_company_id"
  add_foreign_key "directory_entries", "company_directories"
  add_foreign_key "directory_entries", "roles"
  add_foreign_key "directory_invitations", "companies"
  add_foreign_key "directory_invitations", "roles"
  add_foreign_key "invitations", "companies"
  add_foreign_key "notifications", "companies"
  add_foreign_key "notifications", "palette_records"
  add_foreign_key "palette_record_validations", "companies"
  add_foreign_key "palette_record_validations", "palette_records"
  add_foreign_key "palette_record_validations", "users"
  add_foreign_key "palette_records", "companies", column: "creator_company_id"
  add_foreign_key "signup_requests", "roles"
  add_foreign_key "users", "companies"
end
