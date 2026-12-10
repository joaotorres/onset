require "rails_helper"

# SPEC §4, Account tables; Accounts, Name and colors (What is kept).
RSpec.describe User do
  let(:presets) { Player::PRESET_COLORS }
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
