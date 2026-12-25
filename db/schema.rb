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

ActiveRecord::Schema[8.1].define(version: 2026_12_25_180000) do
  create_table "claims", force: :cascade do |t|
    t.integer "game_id", null: false
    t.integer "player_id", null: false
    t.json "card_ids"
    t.integer "result", default: 0, null: false
    t.datetime "started_at", null: false
    t.datetime "resolved_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "penalized", default: false, null: false
    t.index ["game_id"], name: "index_claims_on_game_id"
    t.index ["player_id"], name: "index_claims_on_player_id"
  end

  create_table "game_results", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "mode", null: false
    t.boolean "hide_scores", default: false, null: false
    t.boolean "deck_levels", default: false, null: false
    t.integer "player_count", null: false
    t.integer "bot_count", default: 0, null: false
    t.integer "sets_found", default: 0, null: false
    t.boolean "won", default: false, null: false
    t.boolean "tied", default: false, null: false
    t.integer "fastest_claim_ms"
    t.datetime "finished_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.boolean "win_by_two", default: false, null: false
    t.index ["user_id"], name: "index_game_results_on_user_id"
  end

  create_table "games", force: :cascade do |t|
    t.string "code", limit: 6, null: false
    t.bigint "host_player_id"
    t.datetime "last_activity_at"
    t.datetime "ended_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "status", default: 0, null: false
    t.json "deck", default: []
    t.json "board", default: []
    t.json "discard", default: []
    t.bigint "claim_player_id"
    t.datetime "claim_started_at"
    t.integer "no_set_caller_id"
    t.datetime "no_set_started_at"
    t.json "no_set_voters", default: []
    t.bigint "flash_claim_id"
    t.json "end_game_voters", default: []
    t.json "start_voters", default: []
    t.integer "mode", default: 0, null: false
    t.json "last_dealt", default: []
    t.bigint "no_set_refuser_id"
    t.datetime "no_set_refused_at"
    t.boolean "hide_scores", default: false, null: false
    t.boolean "deck_levels", default: false, null: false
    t.datetime "started_at"
    t.boolean "win_by_two", default: false, null: false
    t.datetime "last_dealt_at"
    t.boolean "first_joiner_hosts", default: false, null: false
    t.index ["code"], name: "index_games_on_code", unique: true
  end

  create_table "login_codes", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "code_digest", null: false
    t.string "link_token_digest"
    t.string "return_to"
    t.integer "tries", default: 0, null: false
    t.datetime "expires_at", null: false
    t.datetime "used_at"
    t.datetime "replaced_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_login_codes_on_email_address"
    t.index ["link_token_digest"], name: "index_login_codes_on_link_token_digest", unique: true
  end

  create_table "login_failures", force: :cascade do |t|
    t.string "key_digest", null: false
    t.integer "failed_count", default: 0, null: false
    t.datetime "last_failed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key_digest"], name: "index_login_failures_on_key_digest", unique: true
  end

  create_table "login_requests", force: :cascade do |t|
    t.string "key_digest", null: false
    t.string "kind", null: false
    t.datetime "created_at", null: false
    t.index ["key_digest", "kind", "created_at"], name: "index_login_requests_on_key_digest_and_kind_and_created_at"
  end

  create_table "players", force: :cascade do |t|
    t.integer "game_id", null: false
    t.bigint "user_id"
    t.string "session_token", null: false
    t.string "name", null: false
    t.string "color", null: false
    t.datetime "last_seen_at"
    t.datetime "left_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "score", default: 0, null: false
    t.datetime "locked_until"
    t.integer "bot_level"
    t.integer "bot_timer", default: 0, null: false
    t.datetime "forfeited_at"
    t.index "game_id, LOWER(name)", name: "index_players_on_game_id_and_lower_name", unique: true
    t.index ["game_id", "color"], name: "index_players_on_game_id_and_color", unique: true
    t.index ["game_id", "user_id"], name: "index_players_on_game_id_and_user_id", unique: true, where: "user_id IS NOT NULL"
    t.index ["game_id"], name: "index_players_on_game_id"
    t.index ["session_token"], name: "index_players_on_session_token", unique: true
  end

  create_table "sessions", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "ip_address"
    t.string "user_agent"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.string "email_address", null: false
    t.string "last_player_name"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "preferred_colors", default: [], null: false
    t.json "last_game_options", default: {}, null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "claims", "games"
  add_foreign_key "claims", "players"
  add_foreign_key "game_results", "users"
  add_foreign_key "players", "games"
  add_foreign_key "sessions", "users"
end
