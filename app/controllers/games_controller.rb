class GamesController < ApplicationController
  include CreatesRooms
  include AnswersCatchUps

  rate_limit(**ROOM_CREATION_LIMIT, only: :create, with: -> {
    flash.now[:alert] = TOO_MANY_ROOMS
    render "lobbies/new", status: :too_many_requests
  })
  # Before the room lookup, so a refused request loads nothing and an unknown room code is counted (§5).
  rate_limit to: 30, within: 1.minute, only: :ready, by: :player_limit_key, name: "ready", with: :refuse_over_limit
  rate_limit to: 30, within: 1.minute, only: :forfeit, by: :player_limit_key, name: "forfeit", with: :refuse_over_limit
  rate_limit to: 30, within: 1.minute, only: [:start, :restart], by: :host_limit_key, name: "host", with: :refuse_over_limit
  before_action :set_game, only: [:show, :start, :restart, :ready, :forfeit]

  def create
    quick = params[:mode] == "quick"
    game = Game.create!(mode: quick ? :quick : :standard, hide_scores: params[:hide_scores] == "1", deck_levels: params[:deck_levels] == "1", win_by_two: quick && params[:win_by_two] == "1")
    # SPEC, AI opponent > Adding a bot from the landing: one bot, skipping the creator's preferred colors.
    bot = game.add_bot!(params[:bot_level], skip_colors: current_user&.preferred_colors || [])
    host_room(game)
    bot_level = bot&.bot_level || "none"
    current_user&.remember_game_options!(game, bot_level:)
    track_game_created(game, bot_level:, created_from: "landing")
    redirect_to join_game_players_path(game.code)
  end

  def show
    return unless catch_up?

    answer_catch_up(
      "board" => {partial: "games/board", locals: {game: @game}},
      "scoreboard" => {partial: "games/scoreboard", locals: {game: @game}},
      "announcement" => {partial: "games/announcement", locals: {game: @game, flash_claim: @game.flash_claim}},
      "room_tile" => {partial: "games/room_tile", locals: {game: @game}}
    )
  end

  def start
    head :forbidden and return unless host?(@game)

    @game.start! if @game.startable?
    head :no_content
  end

  def restart
    head :forbidden and return unless host?(@game)
    @game.restart!
    head :no_content
  end

  def ready
    player = @game.players.find_by(session_token: cookies.encrypted[:player_token])
    head :forbidden and return unless player

    player.seen!
    @game.ended? ? @game.vote_play_again!(player) : @game.vote_start!(player)
    head :no_content
  end

  # A person stops playing for the rest of the game (SPEC, Forfeit); a non-player gets 404, anything the room ignores 204.
  def forfeit
    player = @game.players.find_by!(session_token: cookies.encrypted[:player_token])
    player.seen!
    @game.forfeit!(player)
    head :no_content
  end

  private

  def set_game
    @game = Game.find_by!(code: params[:code])
  end
end
