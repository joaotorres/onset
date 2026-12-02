# Joining and reading the screens in request specs (SPEC.md, 8. Join page and
# 8. Player screen).
module Screens
  # The last response's body, parsed.
  def doc = Nokogiri::HTML(response.body)

  # Posts the join form in the example's own session and returns the player. A
  # playing room is set back to waiting for the post, which a join needs.
  def sign_in_player(name: "Alice", color: "#E74C3C")
    was_playing = game.playing?
    game.update_columns(status: 0) if was_playing
    post game_players_path(game.code), params: {player: {name: name, color: color}}
    game.update_columns(status: 1) if was_playing
    game.reload.players.find_by!(name: name)
  end

  # The player screen's status area.
  def status
    get game_controller_path(game.code)
    doc.at_css("#controller_status")
  end

  def big_screen
    get game_path(game.code)
    doc
  end

  # Sets a cookie for the next request, or deletes it when the value is nil.
  def cookie!(name, value)
    value ? cookies[name] = value : cookies.delete(name)
  end

  # Two renders of a broadcast partial differ only by these, so strip them
  # before comparing: each request's CSRF token and each render's card pattern ids.
  def without_tokens(node)
    node.css('input[name="authenticity_token"]').each(&:remove)
    node
  end

  def stable_pattern_ids(html) = html.gsub(/(stripes-\w+)-\h{8}/, '\1')
end

RSpec.configure { |config| config.include Screens, type: :request }
