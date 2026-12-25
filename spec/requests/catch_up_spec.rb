require "rails_helper"

# SPEC §7, A screen that missed a broadcast catches up; §5, the rows of both addresses.
RSpec.describe "Catching up requests" do
  include ActiveSupport::Testing::TimeHelpers

  let(:game) { Game.create! }
  let(:streams) { Nokogiri::HTML5.fragment(response.body).css("turbo-stream") }

  def ask(path) = get(path, headers: {"Accept" => "text/vnd.turbo-stream.html"})

  def expect_streams(*targets)
    expect(response).to have_http_status(:ok)
    expect(response.media_type).to eq("text/vnd.turbo-stream.html")
    expect(response.headers["Cache-Control"]).to eq("no-store")
    expect(response.headers["Vary"].split(/,\s*/)).to include("Accept")
    expect(streams.map { |s| [s["action"], s["target"]] }).to eq(targets.map { |target| ["replace", target] })
  end

  # The regions as the page draws them.
  def page_regions(*ids)
    ids.map { |id| stable_pattern_ids(without_tokens(doc.at_css("##{id}")).to_html) }
  end

  it "answers the player's status, as the page draws it" do
    sign_in_player
    ask game_controller_path(game.code)
    expect_streams "controller_status"
    answer = page_regions("controller_status")

    get game_controller_path(game.code)
    expect(page_regions("controller_status")).to eq(answer)
  end

  it "counts the player as seen, as the page's load does" do
    alice = sign_in_player
    alice.update_column(:last_seen_at, 1.hour.ago)
    expect { ask game_controller_path(game.code) }.not_to(change { [game.reload.updated_at, alice.reload.updated_at] })
    expect(alice.last_seen_at).to be_within(1.minute).of(Time.current)
  end

  it "answers the big screen's four regions, as the page draws them" do
    create_player(game, name: "Alice")
    regions = %w[board scoreboard announcement room_tile]
    ask game_path(game.code)
    expect_streams(*regions)
    answer = page_regions(*regions)

    get game_path(game.code)
    expect(page_regions(*regions)).to eq(answer)
  end

  it "answers 404 to a browser that is no player of the room, and for no room" do
    ask game_controller_path(game.code)
    expect(response).to have_http_status(:not_found)

    ask game_path("ZZZZ")
    expect(response).to have_http_status(:not_found)
  end

  # Turbo keeps a form's Accept, which lists streams first, through the redirect to the player screen.
  it "answers the page to every other request" do
    sign_in_player
    [nil, "text/html", "*/*", "text/vnd.turbo-stream.html, text/html, application/xhtml+xml"].each do |accept|
      [game_controller_path(game.code), game_path(game.code)].each do |path|
        get path, headers: {"Accept" => accept}.compact
        expect(response.media_type).to eq("text/html"), "#{path} for #{accept.inspect}"
        expect(doc.css("turbo-cable-stream-source")).to be_present
        expect(response.headers["Cache-Control"]).not_to include("no-store")
      end
    end
  end

  it "says on each region which of its timed parts show, and whose status it is" do
    alice = sign_in_player
    bob = create_player(game, name: "Bob")
    expect(status["data-player"]).to eq(alice.id.to_s)
    expect(status["data-timed"]).to be_nil

    game.start!
    bob.update!(locked_until: 1.minute.from_now)
    bob.update!(forfeited_at: Time.current)
    game.update!(no_set_refused_at: Time.current, no_set_caller_id: alice.id, no_set_refuser_id: bob.id)
    timed = "locked-#{bob.id} no-set-blocked forfeit-#{bob.id}"
    expect(status["data-timed"]).to eq(timed)
    expect(big_screen.at_css("#scoreboard")["data-timed"]).to eq("locked-#{bob.id}")
    expect(big_screen.at_css("#announcement")["data-timed"]).to eq("no-set-blocked forfeit-#{bob.id}")

    travel_to 1.hour.from_now do
      expect(status["data-timed"]).to be_nil
      expect(big_screen.css("[data-timed]")).to be_empty
    end
  end
end
