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

ActiveRecord::Schema[8.1].define(version: 2026_07_21_192903) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "candidate_documents", force: :cascade do |t|
    t.bigint "candidate_profile_id", null: false
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "document_type", default: "cv", null: false
    t.bigint "file_size"
    t.string "original_filename"
    t.text "parse_error"
    t.datetime "parsed_at"
    t.integer "parsing_status", default: 0, null: false
    t.jsonb "raw_extraction", default: {}, null: false
    t.datetime "updated_at", null: false
    t.index ["candidate_profile_id"], name: "index_candidate_documents_on_candidate_profile_id"
  end

  create_table "candidate_employment_types", force: :cascade do |t|
    t.bigint "candidate_profile_id", null: false
    t.datetime "created_at", null: false
    t.bigint "employment_type_id", null: false
    t.datetime "updated_at", null: false
    t.index ["candidate_profile_id", "employment_type_id"], name: "idx_on_candidate_profile_id_employment_type_id_6daa35bc22", unique: true
    t.index ["candidate_profile_id"], name: "index_candidate_employment_types_on_candidate_profile_id"
    t.index ["employment_type_id"], name: "index_candidate_employment_types_on_employment_type_id"
  end

  create_table "candidate_languages", force: :cascade do |t|
    t.bigint "candidate_profile_id", null: false
    t.datetime "created_at", null: false
    t.bigint "language_id", null: false
    t.string "level"
    t.datetime "updated_at", null: false
    t.index ["candidate_profile_id", "language_id"], name: "idx_on_candidate_profile_id_language_id_e7df01ffda", unique: true
    t.index ["candidate_profile_id"], name: "index_candidate_languages_on_candidate_profile_id"
    t.index ["language_id"], name: "index_candidate_languages_on_language_id"
  end

  create_table "candidate_profiles", force: :cascade do |t|
    t.string "available_days", default: [], null: false, array: true
    t.date "available_from"
    t.decimal "average_daily_revenue", precision: 10, scale: 2
    t.string "big_number"
    t.integer "big_registration_status"
    t.string "city"
    t.boolean "consent", default: false, null: false
    t.string "country"
    t.datetime "created_at", null: false
    t.integer "desired_percentage"
    t.decimal "desired_salary", precision: 10, scale: 2
    t.string "email"
    t.jsonb "extraction_metadata", default: {}, null: false
    t.string "first_name"
    t.text "internal_notes"
    t.bigint "job_function_id"
    t.string "last_name"
    t.integer "max_travel_time"
    t.text "motivation"
    t.string "notice_period"
    t.integer "onboarding_status", default: 0, null: false
    t.string "phone"
    t.text "professional_summary"
    t.text "reason_for_looking"
    t.integer "search_status"
    t.string "transport_types", default: [], null: false, array: true
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.integer "years_experience"
    t.index ["job_function_id"], name: "index_candidate_profiles_on_job_function_id"
    t.index ["user_id"], name: "index_candidate_profiles_on_user_id", unique: true
  end

  create_table "candidate_regions", force: :cascade do |t|
    t.bigint "candidate_profile_id", null: false
    t.datetime "created_at", null: false
    t.bigint "region_id", null: false
    t.datetime "updated_at", null: false
    t.index ["candidate_profile_id", "region_id"], name: "index_candidate_regions_on_candidate_profile_id_and_region_id", unique: true
    t.index ["candidate_profile_id"], name: "index_candidate_regions_on_candidate_profile_id"
    t.index ["region_id"], name: "index_candidate_regions_on_region_id"
  end

  create_table "candidate_skills", force: :cascade do |t|
    t.bigint "candidate_profile_id", null: false
    t.datetime "created_at", null: false
    t.string "custom_name"
    t.bigint "skill_id"
    t.integer "source", default: 0, null: false
    t.datetime "updated_at", null: false
    t.index ["candidate_profile_id", "skill_id"], name: "index_candidate_skills_on_candidate_profile_id_and_skill_id", unique: true
    t.index ["candidate_profile_id"], name: "index_candidate_skills_on_candidate_profile_id"
    t.index ["skill_id"], name: "index_candidate_skills_on_skill_id"
  end

  create_table "educations", force: :cascade do |t|
    t.bigint "candidate_profile_id", null: false
    t.string "city_country"
    t.datetime "created_at", null: false
    t.date "end_date"
    t.string "institution"
    t.integer "level"
    t.date "start_date"
    t.string "study"
    t.datetime "updated_at", null: false
    t.index ["candidate_profile_id"], name: "index_educations_on_candidate_profile_id"
  end

  create_table "employment_types", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "key", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_employment_types_on_key", unique: true
  end

  create_table "job_functions", force: :cascade do |t|
    t.boolean "clinical", default: false, null: false
    t.datetime "created_at", null: false
    t.string "key", null: false
    t.string "name", null: false
    t.boolean "requires_big", default: false, null: false
    t.bigint "skill_group_id", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_job_functions_on_key", unique: true
    t.index ["skill_group_id"], name: "index_job_functions_on_skill_group_id"
  end

  create_table "languages", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_languages_on_name", unique: true
  end

  create_table "regions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_regions_on_name", unique: true
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "skill_groups", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_skill_groups_on_name", unique: true
  end

  create_table "skills", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "skill_group_id", null: false
    t.datetime "updated_at", null: false
    t.index ["skill_group_id", "name"], name: "index_skills_on_skill_group_id_and_name", unique: true
    t.index ["skill_group_id"], name: "index_skills_on_skill_group_id"
  end

  create_table "users", force: :cascade do |t|
    t.boolean "admin", default: false, null: false
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  create_table "work_experiences", force: :cascade do |t|
    t.bigint "candidate_profile_id", null: false
    t.string "company_name"
    t.datetime "created_at", null: false
    t.boolean "current_job", default: false, null: false
    t.date "end_date"
    t.string "job_title"
    t.text "responsibilities"
    t.date "start_date"
    t.datetime "updated_at", null: false
    t.index ["candidate_profile_id"], name: "index_work_experiences_on_candidate_profile_id"
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "candidate_documents", "candidate_profiles"
  add_foreign_key "candidate_employment_types", "candidate_profiles"
  add_foreign_key "candidate_employment_types", "employment_types"
  add_foreign_key "candidate_languages", "candidate_profiles"
  add_foreign_key "candidate_languages", "languages"
  add_foreign_key "candidate_profiles", "job_functions"
  add_foreign_key "candidate_profiles", "users"
  add_foreign_key "candidate_regions", "candidate_profiles"
  add_foreign_key "candidate_regions", "regions"
  add_foreign_key "candidate_skills", "candidate_profiles"
  add_foreign_key "candidate_skills", "skills"
  add_foreign_key "educations", "candidate_profiles"
  add_foreign_key "job_functions", "skill_groups"
  add_foreign_key "sessions", "users"
  add_foreign_key "skills", "skill_groups"
  add_foreign_key "work_experiences", "candidate_profiles"
end
