require "rails_helper"

# SPEC §4, Account tables; Accounts, Name and colors (What is kept).
RSpec.describe User do
  let(:ada) { User.new(email_address: "ada@example.com") }

  describe "#preferred_colors" do
    it "defaults to none" do
      expect(User.create!(email_address: "bob@example.com").preferred_colors).to eq([])
    end

    it "takes 0 to 3 different player colors, in the order given" do
      [[], [presets[4]], [presets[3], presets[0]], [presets[7], presets[1], presets[5]]].each do |colors|
        ada.preferred_colors = colors
        expect(ada).to be_valid
        ada.save!
        expect(ada.reload.preferred_colors).to eq(colors)
      end
    end

    it "refuses 4 colors, a repeat and a hex that is not a preset" do
      [presets.first(4), [presets[0], presets[0]], ["#123456"], ["#e74c3c"], [nil], "red"].each do |colors|
        ada.preferred_colors = colors
        expect(ada).not_to be_valid
        expect(ada.errors[:preferred_colors]).to eq(["Pick up to 3 different colors."])
      end
    end
  end

  # SPEC, Accounts, Last game options.
  describe "#last_game_options" do
    it "defaults to an empty hash, read as the landing's defaults" do
      user = User.create!(email_address: "bob@example.com")
      expect(user.reload.read_attribute(:last_game_options)).to eq({})
      expect(user.game_options).to eq(mode: "standard", hide_scores: false, deck_levels: false, win_by_two: false, bot_level: "none")
    end

    it "reads unexpected values leniently as the defaults" do
      [{"mode" => "bogus", "hide_scores" => "1", "deck_levels" => 1, "win_by_two" => "1", "bot_level" => "bogus"}, {"mode" => nil, "bot_level" => true}, "junk", nil].each do |stored|
        ada.last_game_options = stored
        expect(ada.game_options).to eq(mode: "standard", hide_scores: false, deck_levels: false, win_by_two: false, bot_level: "none")
      end
    end

    it "reads a saved bot level, and options saved before the bot choice as No bot" do
      %w[easy medium hard none].each do |level|
        ada.last_game_options = {"mode" => "quick", "bot_level" => level}
        expect(ada.game_options[:bot_level]).to eq(level)
      end
      ada.last_game_options = {"mode" => "quick", "hide_scores" => true, "deck_levels" => true}
      expect(ada.game_options).to eq(mode: "quick", hide_scores: true, deck_levels: true, win_by_two: false, bot_level: "none")
      ada.last_game_options = {"mode" => "quick", "win_by_two" => true}
      expect(ada.game_options[:win_by_two]).to be true
    end

    it "remembers all three options of a created room and its bot level, off ones and No bot too" do
      ada.save!
      ada.remember_game_options!(Game.create!(mode: :quick, hide_scores: true, deck_levels: true, win_by_two: true), bot_level: "hard")
      expect(ada.reload.read_attribute(:last_game_options)).to eq("mode" => "quick", "hide_scores" => true, "deck_levels" => true, "win_by_two" => true, "bot_level" => "hard")
      expect(ada.game_options).to eq(mode: "quick", hide_scores: true, deck_levels: true, win_by_two: true, bot_level: "hard")

      ada.remember_game_options!(Game.create!, bot_level: "none")
      expect(ada.reload.read_attribute(:last_game_options)).to eq("mode" => "standard", "hide_scores" => false, "deck_levels" => false, "win_by_two" => false, "bot_level" => "none")
    end
  end

  describe "the account's name (last_player_name) saved from the page" do
    it "is present and at most 20 characters, as a Player's name" do
      ada.last_player_name = " "
      expect(ada.valid?(:name_and_colors)).to be(false)
      expect(ada.errors.messages_for(:last_player_name)).to eq(["can't be blank"])

      ada.last_player_name = "a" * 21
      expect(ada.valid?(:name_and_colors)).to be(false)

      ada.last_player_name = "a" * 20
      expect(ada.valid?(:name_and_colors)).to be(true)
    end

    it "is not checked when a join writes it back or the User has none" do
      ada.last_player_name = nil
      expect(ada).to be_valid
    end
  end
end
