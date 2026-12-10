require "rails_helper"

# SPEC, Accounts, Deleting an account (What it deletes).
RSpec.describe User, "#delete_account!" do
  let(:game) { Game.create! }
  let!(:ada) { User.create!(email_address: "ada@example.com") }
  let!(:bob) { User.create!(email_address: "bob@example.com") }

  def result(user) = GameResult.create!(user: user, mode: "standard", player_count: 2, finished_at: Time.current)

  def code_for(email) = LoginCode.issue(email, return_to: "/")

  before do
    2.times { ada.sessions.create!(ip_address: "1.2.3.4", user_agent: "x") }
    bob.sessions.create!(ip_address: "1.2.3.4", user_agent: "x")
    result(ada)
    result(bob)
    code_for("ada@example.com")
    code_for("bob@example.com")
  end

  it "deletes the user, its sessions, its results and the codes for its email" do
    ada.delete_account!
    expect(User.where(email_address: "ada@example.com")).to be_empty
    expect(Session.where(user_id: ada.id)).to be_empty
    expect(GameResult.where(user_id: ada.id)).to be_empty
    expect(LoginCode.where(email_address: "ada@example.com")).to be_empty
  end

  it "leaves every other user's rows alone" do
    ada.delete_account!
    expect(User.find(bob.id)).to be_present
    expect(bob.sessions.count).to eq(1)
    expect(bob.game_results.count).to eq(1)
    expect(LoginCode.where(email_address: "bob@example.com").count).to eq(1)
  end

  it "sets user_id to nil on its Players, which keep their name, color and score" do
    player = create_player(game, name: "Ada", user_id: ada.id)
    player.update_columns(score: 3)
    other = create_player(game, name: "Bob", user_id: bob.id)
    color = player.color

    expect_any_instance_of(Player).not_to receive(:broadcast_refresh_later_to)
    ada.delete_account!

    player.reload
    expect(player).to have_attributes(user_id: nil, name: "Ada", color: color, score: 3)
    expect(other.reload.user_id).to eq(bob.id)
  end

  it "keeps the login limit rows" do
    LoginFailure.create!(key_digest: LoginKey.email("ada@example.com"), failed_count: 2, last_failed_at: Time.current)
    LoginRequest.create!(key_digest: LoginKey.email("ada@example.com"), kind: LoginRequest::CODE_SENT)
    ada.delete_account!
    expect(LoginFailure.count).to eq(1)
    expect(LoginRequest.count).to eq(1)
  end

  it "deletes nothing when it fails part way" do
    allow(GameResult).to receive(:where).and_raise("boom")
    expect { ada.delete_account! }.to raise_error("boom")
    expect(User.find(ada.id).sessions.count).to eq(2)
  end
end
