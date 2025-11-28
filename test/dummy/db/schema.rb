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

ActiveRecord::Schema[8.1].define(version: 2025_10_29_152453) do
  create_table "mini_telemetry_errors", force: :cascade do |t|
    t.text "backtrace", null: false
    t.datetime "created_at", null: false
    t.string "error_class", null: false
    t.string "fingerprint", null: false
    t.string "message", null: false
    t.datetime "resolved_at"
    t.string "severity", null: false
    t.string "source", null: false
    t.datetime "updated_at", null: false
    t.index ["fingerprint"], name: "index_mini_telemetry_errors_on_fingerprint", unique: true
  end

  create_table "mini_telemetry_events", force: :cascade do |t|
    t.integer "allocations", null: false
    t.float "cpu_time", null: false
    t.datetime "created_at", null: false
    t.float "duration", null: false
    t.float "end", null: false
    t.boolean "errored", default: false, null: false
    t.float "gc_time", null: false
    t.integer "identifier_id", null: false
    t.float "idle_time", null: false
    t.json "payload"
    t.float "time", null: false
    t.string "transaction_id", null: false
    t.datetime "updated_at", null: false
    t.index ["errored"], name: "index_mini_telemetry_events_on_errored"
    t.index ["identifier_id", "created_at"], name: "index_mini_telemetry_events_on_identifier_id_and_created_at"
    t.index ["identifier_id", "duration"], name: "index_mini_telemetry_events_on_identifier_id_and_duration"
    t.index ["identifier_id"], name: "index_mini_telemetry_events_on_identifier_id"
  end

  create_table "mini_telemetry_identifiers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "event_name", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_mini_telemetry_identifiers_on_name", unique: true
  end

  create_table "mini_telemetry_occurrences", force: :cascade do |t|
    t.json "context"
    t.datetime "created_at", null: false
    t.integer "error_id", null: false
    t.datetime "updated_at", null: false
    t.index ["error_id"], name: "index_mini_telemetry_occurrences_on_error_id"
  end

  add_foreign_key "mini_telemetry_events", "mini_telemetry_identifiers", column: "identifier_id"
  add_foreign_key "mini_telemetry_occurrences", "mini_telemetry_errors", column: "error_id"
end
