require "rails_helper"

# SPEC, Accounts, Name and colors, Login, Claim profile (At login) and Stats; §5 Routes; §17 Custom events.
RSpec.describe "Name and colors", type: :request do
  let(:game) { Game.create! }

  def hidden_colors = doc.css("input[type=hidden][name='preferred_colors[]']").map { |input| input["value"] }

  def swatches = doc.css("fieldset input[type=checkbox]")

  # A form with no swatch marked sends no preferred_colors field at all.
  def save(name: "Ada", colors: [], return_to: nil)
    patch account_path, params: {name: name, preferred_colors: colors.presence, return_to: return_to}.compact
  end

  describe "the login step" do
    it "sends a first login by code to the page, carrying the return address" do
      log_in("ada@example.com", return_to: "/stats")
      expect(response).to redirect_to(edit_account_path(return_to: "/stats"))
    end

    it "sends a first login by link there too" do
      request_code("ada@example.com", return_to: "/how-to-play")
      post emailed_link_path
      expect(response).to redirect_to(edit_account_path(return_to: "/how-to-play"))
    end

    it "keeps the logged_in event on the flash to the page" do
      log_in("ada@example.com")
      follow_redirect!
      expect(tracked_events).to eq([["logged_in", {"method" => "code", "new_account" => true}]])
    end

    it "sends a User with no name there, and a User with a name straight on to the return address" do
      User.create!(email_address: "bob@example.com")
      log_in("bob@example.com", return_to: "/stats")
      expect(response).to redirect_to(edit_account_path(return_to: "/stats"))

      reset!
      User.create!(email_address: "ada@example.com", last_player_name: "Ada")
      log_in("ada@example.com", return_to: "/stats")
      expect(response).to redirect_to("/stats")

      reset!
      request_code("ada@example.com", return_to: "/stats")
      post emailed_link_path
      expect(response).to redirect_to("/stats")
    end

    it "leaves the User logged in when the page is left, and the next login opens it again" do
      log_in("ada@example.com")
      get root_path
      expect(doc.css("#account_links a, #account_links button").map(&:text)).to eq(["Your stats", "Log out"])

      reset!
      log_in("ada@example.com")
      expect(response).to redirect_to(edit_account_path(return_to: "/"))
    end

    it "fills the page with the claimed guest Player's name and color" do
      post game_players_path(game.code), params: {player: {name: "Ada G", color: presets[4]}}
      log_in("ada@example.com")
      follow_redirect!
      expect(doc.at_css("input[name=name]")["value"]).to eq("Ada G")
      expect(hidden_colors).to eq([presets[4]])
      expect(swatches.count { |box| box["checked"] }).to eq(1)
    end
  end

  describe "GET /account/edit" do
    it "sends a guest to log in and back" do
      get edit_account_path
      expect(response).to redirect_to(login_path(return_to: "/account/edit"))
    end

    describe "logged in with a name and colors" do
      before do
        User.create!(email_address: "ada@example.com", last_player_name: "Ada", preferred_colors: [presets[3], presets[0]])
        log_in("ada@example.com")
        get edit_account_path
      end

      it "opens the form page shell, noindex, with its words" do
        expect(response).to have_http_status(:ok)
        expect(response.headers["X-Robots-Tag"]).to eq("noindex")
        expect(doc.at_css("main .max-w-md")).to be_present
        expect(doc.at_css("h1").text).to eq("Your name and colors")
        expect(doc.at_css("h1 + p").text).to eq("With a name and a color, opening a room's link joins you straight in.")
        expect(doc.at_css("form fieldset legend").text).to eq("Preferred colors")
        expect(doc.at_css("form fieldset").text).to include("Tap up to 3, in order. In a room you get the first one still free.")
        expect(doc.at_css("form[action='/account'] button[type=submit]").text).to eq("Save")
      end

      it "prefills the name and the marks, and goes back to the stats on Save" do
        field = doc.at_css("input[name=name]")
        expect(field["value"]).to eq("Ada")
        expect(field["maxlength"]).to eq("20")
        expect(field["placeholder"]).to be_nil
        expect(doc.at_css("label[for=#{field["id"]}]").text).to eq("Your name")
        expect(hidden_colors).to eq([presets[3], presets[0]])
        expect(doc.at_css("input[name=return_to]")["value"]).to eq("/stats")
      end

      it "draws the 8 swatches as unnamed checkboxes with their accessible names" do
        expect(swatches.size).to eq(8)
        expect(swatches.map { |box| box["name"] }.compact).to be_empty
        expect(swatches.map { |box| box["aria-label"] }).to eq(
          ["Color 1, preference 2", "Color 2", "Color 3", "Color 4, preference 1", "Color 5", "Color 6", "Color 7", "Color 8"]
        )
        expect(swatches.map { |box| box["checked"].present? }).to eq([true, false, false, true, false, false, false, false])
        expect(swatches.map { |box| box["aria-disabled"] }.compact).to be_empty
      end
    end

    it "marks nothing for a first login with nothing to claim" do
      log_in("ada@example.com")
      follow_redirect!
      expect(doc.at_css("input[name=name]")["value"]).to be_blank
      expect(hidden_colors).to be_empty
      expect(swatches.select { |box| box["checked"] }).to be_empty
    end

    it "reads a return address on the page itself as the stats, and one off the site as the landing" do
      User.create!(email_address: "ada@example.com", last_player_name: "Ada")
      log_in("ada@example.com")
      get edit_account_path(return_to: "/account/edit")
      expect(doc.at_css("input[name=return_to]")["value"]).to eq("/stats")
      get edit_account_path(return_to: "https://evil.example/")
      expect(doc.at_css("input[name=return_to]")["value"]).to eq("/")
      get edit_account_path(return_to: "/how-to-play")
      expect(doc.at_css("input[name=return_to]")["value"]).to eq("/how-to-play")
    end
  end

  describe "PATCH /account" do
    it "changes nothing for a guest and goes to /login" do
      ada = User.create!(email_address: "ada@example.com")
      save
      expect(response).to redirect_to(login_path)
      expect(ada.reload.last_player_name).to be_nil
    end

    describe "logged in" do
      let!(:ada) { User.create!(email_address: "ada@example.com") }

      # Opens the page, which also sends the logged_in event waiting in the flash.
      before do
        log_in("ada@example.com")
        follow_redirect!
      end

      it "stores the name and the colors in the order sent, and goes to the return address" do
        save(name: "Ada L", colors: [presets[5], presets[1], presets[6]], return_to: "/how-to-play")
        expect(response).to redirect_to("/how-to-play")
        ada.reload
        expect(ada.last_player_name).to eq("Ada L")
        expect(ada.preferred_colors).to eq([presets[5], presets[1], presets[6]])
      end

      it "stores [] when none are marked" do
        ada.update!(preferred_colors: [presets[0]])
        save(colors: [])
        expect(response).to redirect_to("/stats")
        expect(ada.reload.preferred_colors).to eq([])
      end

      it "goes to /stats with no return address or one on the page itself, and never off the site" do
        save
        expect(response).to redirect_to("/stats")
        save(return_to: "/account/edit")
        expect(response).to redirect_to("/stats")
        save(return_to: "https://evil.example/")
        expect(response).to redirect_to("/")
        save(return_to: "//evil.example")
        expect(response).to redirect_to("/")
      end

      it "comes back with the join page's name message under the field for a blank name, saving nothing" do
        ada.update!(last_player_name: "Old", preferred_colors: [presets[2]])
        save(name: "  ", colors: [presets[0]])
        expect(response).to have_http_status(:unprocessable_content)
        error = doc.at_css("#name_error")
        expect(error.text).to eq("Name can't be blank")
        expect(doc.at_css("input[name=name]")["aria-invalid"]).to eq("true")
        expect(hidden_colors).to eq([presets[0]])
        expect(ada.reload.last_player_name).to eq("Old")
        expect(ada.preferred_colors).to eq([presets[2]])
      end

      it "refuses a name over 20 characters" do
        save(name: "a" * 21)
        expect(response).to have_http_status(:unprocessable_content)
        expect(doc.at_css("#name_error").text).to eq("Name is too long (maximum is 20 characters)")
      end

      it "brings the page back with the colors message in the base error box, saving nothing, the name included" do
        bad = [presets.first(4), [presets[0], presets[0]], ["#123456"]]
        bad.each do |colors|
          save(name: "New name", colors: colors)
          expect(response).to have_http_status(:unprocessable_content)
          box = doc.at_css("[role=alert]")
          expect(box.text.strip).to eq("Pick up to 3 different colors.")
          expect(doc.at_css("input[name=name]")["value"]).to eq("New name")
          ada.reload
          expect(ada.last_player_name).to be_nil
          expect(ada.preferred_colors).to eq([])
        end
      end

      it "tracks name_and_colors_saved once with first_time and color_count, never the name or colors" do
        save(name: "Ada Secret", colors: [presets[1], presets[2]])
        follow_redirect!
        expect(tracked_events).to eq([["name_and_colors_saved", {"first_time" => true, "color_count" => 2}]])
        expect(tracked_events.to_json).not_to include("Ada Secret")

        save(name: "Ada Again", colors: [])
        follow_redirect!
        expect(tracked_events).to eq([["name_and_colors_saved", {"first_time" => false, "color_count" => 0}]])
      end

      it "tracks nothing for a refused save" do
        save(name: "")
        expect(tracked_events).to eq([])
        expect(flash[:tracked_events]).to be_blank
      end
    end
  end

  describe "the stats page" do
    def name_line = doc.at_css("[data-name-line]")

    before { User.create!(email_address: "ada@example.com", last_player_name: "Ada", preferred_colors: [presets[3], presets[0]]) }

    it "shows the name, the colors as named dots in order and the Change name and colors link" do
      log_in("ada@example.com")
      get stats_path
      expect(name_line.at_css("p, span").text).to eq("Ada")
      dots = name_line.css("ol[aria-label='Preferred colors'] li")
      expect(dots.map { |dot| dot["role"] }).to eq(%w[img img])
      expect(dots.map { |dot| dot["aria-label"] }).to eq(["Color 4", "Color 1"])
      expect(dots.map { |dot| dot["style"] }).to eq(["background-color: #{presets[3]}", "background-color: #{presets[0]}"])
      link = doc.at_css("a[href='#{edit_account_path}']")
      expect(link.text).to eq("Change name and colors")
    end

    it "reads No name yet for a User with no name, and no dots for no colors" do
      User.find_by!(email_address: "ada@example.com").update!(last_player_name: nil, preferred_colors: [])
      log_in("ada@example.com", return_to: "/stats")
      get stats_path
      expect(name_line.text.squish).to eq("No name yet")
      expect(name_line.at_css("ol")).to be_nil
      expect(doc.at_css("a[href='/account/edit']").text).to eq("Change name and colors")
    end
  end
end
