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

ActiveRecord::Schema[8.1].define(version: 2026_12_03_100000) do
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
    t.index ["code"], name: "index_games_on_code", unique: true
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
    t.index "game_id, LOWER(name)", name: "index_players_on_game_id_and_lower_name", unique: true
    t.index ["game_id", "color"], name: "index_players_on_game_id_and_color", unique: true
    t.index ["game_id"], name: "index_players_on_game_id"
    t.index ["session_token"], name: "index_players_on_session_token", unique: true
  end

  add_foreign_key "claims", "games"
  add_foreign_key "claims", "players"
  add_foreign_key "players", "games"
end
