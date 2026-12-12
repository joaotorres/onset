require "rails_helper"

# SPEC §8 Tap feedback (Pressed: the board's cards where a tap does something);
# DESIGN v25, Components > Card pressed ring.
RSpec.describe "The card pressed ring", type: :system do
  include_context "card ring"

  def expect_ring(look, theme)
    expect(look["shown"]).to be(true)
    expect([look["width"], look["style"]]).to eq(["3px", "solid"])
    expect(look["color"]).to eq(color((theme == :light) ? "gray-600" : "gray-300"))
    top, left, *size = look["box"].map(&:to_f)
    expect([top, left]).to eq([-3, -3])
    expect(size.zip(look["wrapper"]).map { |ring, wrapper| ring - wrapper }).to all(be_within(0.01).of(6))
  end

  [[375, 667], [1024, 640]].each do |width, height|
    [:dark, :light].each do |theme|
      it "rings an idle card while held, in #{theme} at #{width}x#{height}, its face unchanged" do
        in_theme(theme)
        resize(width, height)
        game = ada_playing
        visit game_controller_path(game.code)
        card = find("#board_card_4")
        page.execute_script("arguments[0].scrollIntoView({block: 'center'})", card)
        pointer_away

        rest = ring_of(card)
        expect(rest["shown"]).to be(false)
        press(card)
        held = ring_of(card)
        expect_ring(held, theme)
        expect(held["face"]).to eq(rest["face"])
        let_go
        expect(ring_of(card)["shown"]).to be(false)
        expect(game.claims.count).to eq(0)
      end
    end
  end

  [:dark, :light].each do |theme|
    it "rings a card during the player's own claim while held, over a pick's yellow border, in #{theme}" do
      in_theme(theme)
      resize(375, 667)
      game = ada_playing
      game.try_claim!(game.players.order(:id).first)
      visit game_controller_path(game.code)
      expect(page).to have_content("Your SET!")

      plain = find("#board_card_2")
      pointer_away
      press(plain)
      expect_ring(ring_of(plain), theme)
      let_go
      expect(ring_of(plain)["shown"]).to be(false)
      expect(plain["aria-pressed"]).to eq("false")

      find("#board_card_5").click
      picked = find("#board_card_5[aria-pressed=true][data-claim-border=pick]")
      pointer_away
      border = ring_of(picked)["shadow"]
      press(picked)
      held = ring_of(picked)
      expect_ring(held, theme)
      expect(held["shadow"]).to eq(border)
      let_go
      expect(ring_of(picked)["shown"]).to be(false)
      expect(find("#board_card_5")["aria-pressed"]).to eq("true")
    end
  end

  it "shows no ring on a read-only card: the big screen, another player's claim, a found Set" do
    in_theme(:dark)
    resize(375, 667)
    game = ada_playing
    ben = game.players.find_by!(name: "Ben")

    game.try_claim!(ben)
    visit game_controller_path(game.code)
    expect(page).to have_content("is calling SET!")
    card = find("[data-card-id='4']")
    press(card)
    expect(ring_of(card)["shown"]).to be(false)
    let_go

    game.release_claim!
    claim = game.claims.create!(player: ben, result: :correct, card_ids: game.board.first(3), started_at: Time.current, resolved_at: Time.current)
    game.update!(flash_claim_id: claim.id, last_dealt: game.board.last(3))
    visit game_controller_path(game.code)
    expect(page).to have_css("[data-found-panel]")
    card = find("[data-card-id='4']")
    press(card)
    expect(ring_of(card)["shown"]).to be(false)
    let_go

    resize(1280, 800)
    visit game_path(game.code)
    card = first("[data-board-card]")
    press(card)
    expect(ring_of(card)["shown"]).to be(false)
    let_go
  end
end
