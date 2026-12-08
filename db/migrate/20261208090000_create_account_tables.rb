# SPEC §4, Account tables: the tables behind logging in with an emailed code (ticket 130).
# Additive only. game_results and players.user_id come with their own tickets.
class CreateAccountTables < ActiveRecord::Migration[8.1]
  def change
    create_table :users do |t|
      t.string :email_address, null: false
      t.string :last_player_name
      t.timestamps
    end
    add_index :users, :email_address, unique: true

    create_table :sessions do |t|
      t.references :user, null: false, foreign_key: true
      t.string :ip_address
      t.string :user_agent
      t.timestamps
    end

    create_table :login_codes do |t|
      t.string :email_address, null: false
      t.string :code_digest, null: false
      t.string :link_token_digest
      t.string :return_to
      t.integer :tries, null: false, default: 0
      t.datetime :expires_at, null: false
      t.datetime :used_at
      t.datetime :replaced_at
      t.timestamps
    end
    add_index :login_codes, :email_address
    add_index :login_codes, :link_token_digest, unique: true

    create_table :login_failures do |t|
      t.string :key_digest, null: false
      t.integer :failed_count, null: false, default: 0
      t.datetime :last_failed_at
      t.timestamps
    end
    add_index :login_failures, :key_digest, unique: true

    create_table :login_requests do |t|
      t.string :key_digest, null: false
      t.string :kind, null: false
      t.datetime :created_at, null: false
    end
    add_index :login_requests, [:key_digest, :kind, :created_at]
  end
end
