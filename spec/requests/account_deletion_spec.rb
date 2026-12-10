require "rails_helper"

# SPEC, Accounts, Deleting an account; DESIGN v17, Screens > Delete account and Stats.
RSpec.describe "Account deletion", type: :request do
  let(:game) { Game.create! }

  def cookie_deleted?(name) = cookie_line(name).to_s.match?(/\A#{name}=(;|\z)/) && cookie_line(name).match?(/expires=Thu, 01 Jan 1970|max-age=0/i)

  describe "GET /account/delete" do
    it "sends a guest to log in and back" do
      get delete_account_path
      expect(response).to redirect_to(login_path(return_to: "/account/delete"))
    end

    describe "logged in" do
      before do
        log_in("ada@example.com")
        get delete_account_path
      end

      it "asks in the form page shell, noindex" do
        expect(response).to have_http_status(:ok)
        expect(response.headers["X-Robots-Tag"]).to eq("noindex")
        expect(doc.at_css("h1").text).to eq("Delete your account?")
        expect(doc.at_css("main .max-w-md")).to be_present
        expect(doc.at_css("h1 + p").text.squish).to eq("This deletes the account for ada@example.com and your stats for good. It can't be undone. Rooms you're playing in carry on, with you as a guest.")
        expect(doc.at_css("h1 + p span").text).to eq("ada@example.com")
      end

      it "has a Delete account button sending DELETE /account and a Keep my account link to the stats" do
        form = doc.at_css("form[action='#{account_path}']")
        expect(form.at_css("input[name=_method]")["value"]).to eq("delete")
        expect(form.at_css("button").text).to eq("Delete account")
        expect(form.at_css("button")["class"]).to include("bg-red-600", "text-white")
        keep = doc.at_css("a[href='#{stats_path}']", text: "Keep my account") || doc.css("main a").find { |a| a.text == "Keep my account" }
        expect(keep["href"]).to eq("/stats")
        expect(doc.css("main [class*='bg-blue-600']")).to be_empty # the one filled button on the page
      end

      it "carries the settings menu and the byline footer" do
        expect(doc.at_css("[data-controller=settings]")).to be_present
        expect(response.body).to include("byline-footer")
      end
    end
  end

  describe "DELETE /account" do
    it "changes nothing for a guest and goes to log in" do
      User.create!(email_address: "ada@example.com")
      delete account_path
      expect(response).to redirect_to(login_path)
      expect(User.count).to eq(1)
    end

    describe "logged in" do
      let(:ada) { User.find_by!(email_address: "ada@example.com") }

      before do
        log_in("ada@example.com")
        GameResult.create!(user: ada, mode: "standard", player_count: 2, finished_at: Time.current)
        ada.sessions.create!(ip_address: "9.9.9.9", user_agent: "other browser")
        @player = create_player(game, name: "Ada", user_id: ada.id)
      end

      it "deletes the account and its rows, and leaves the Player in its room as a guest" do
        delete account_path
        expect(response).to have_http_status(:see_other)
        expect(response).to redirect_to(root_path)
        expect(User.count).to eq(0)
        expect(Session.count).to eq(0)
        expect(GameResult.count).to eq(0)
        expect(@player.reload).to have_attributes(user_id: nil, name: "Ada")
      end

      it "clears this browser's cookies and its login in progress" do
        expect(cookies[:known_browser]).to be_present
        delete account_path
        expect(cookie_deleted?("session_id")).to be(true)
        expect(cookie_deleted?("known_browser")).to be(true)
        follow_redirect!
        expect(doc.at_css("#account_links a").text).to eq("Log in")
        expect(doc.text).not_to include("ada@example.com")
      end

      it "clears a login in progress held in the Rails session" do
        post login_path, params: {email: "bob@example.com"}
        delete account_path
        get login_code_path
        expect(response).to redirect_to(login_path)
      end

      it "shows the notice once, as role=status, and sends account_deleted with no properties" do
        delete account_path
        follow_redirect!
        notice = doc.at_css("[role=status]")
        expect(notice.text.strip).to eq("Your account and your stats are deleted.")
        expect(notice.at_css("button")).to be_nil
        expect(tracked_events.last).to eq(["account_deleted", {}])
        get root_path
        expect(doc.at_css("[role=status]")).to be_nil
        expect(tracked_events).to eq([])
      end

      it "keeps the login limit rows for its email and lets a later login start with no stats" do
        LoginRequest.create!(key_digest: LoginKey.email("ada@example.com"), kind: LoginRequest::CODE_SENT)
        before = [LoginRequest.count, LoginFailure.count]
        delete account_path
        expect([LoginRequest.count, LoginFailure.count]).to eq(before)
        log_in("ada@example.com")
        expect(User.find_by!(email_address: "ada@example.com").game_results.count).to eq(0)
      end

      it "logs a second browser out on its next request" do
        other = ada.sessions.order(:id).last
        delete account_path
        expect(Session.find_by(id: other.id)).to be_nil
      end
    end
  end

  describe "a room in play" do
    it "ends without a result for the deleted User's Player" do
      ada = User.create!(email_address: "ada@example.com")
      bob = User.create!(email_address: "bob@example.com")
      a = create_player(game, name: "Ada", user_id: ada.id)
      create_player(game, name: "Bob", user_id: bob.id)
      game.start!
      ada.delete_account!
      game.update!(status: :ended)
      expect(GameResult.pluck(:user_id)).to eq([bob.id])
      expect(a.reload.user_id).to be_nil
    end
  end

  describe "the stats page" do
    it "shows Delete account alone at the foot, Log out being at the top" do
      log_in
      get stats_path
      link = doc.css("main a").find { |a| a.text == "Delete account" }
      expect(link["href"]).to eq("/account/delete")
      expect(doc.css("form[action='#{logout_path}']").size).to eq(1)
      expect(doc.at_css("nav form[action='#{logout_path}']")).to be_present
      expect(link.parent.element_children.last).to eq(link)
    end
  end
end
