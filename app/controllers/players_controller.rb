class PlayersController < ApplicationController
  before_action :set_game
  before_action :set_color_owners, :set_free_colors, only: [:new, :join, :create]
  helper_method :full?
  rate_limit to: 20, within: 1.minute, only: :create, with: -> {
    @player = Player.new(color: first_free_color)
    flash.now[:alert] = "Too many join attempts. Try again in a minute."
    render :new, status: :too_many_requests
  }

  def join
    @player = Player.new(color: first_free_color)
    render :new
  end

  def new
    @player = Player.new(color: first_free_color)
  end

  def create
    unless @game.waiting?
      redirect_to join_game_players_path(@game.code), alert: "This game has already started." and return
    end

    @player = @game.players.build(player_params)
    if save_player
      # SPEC.md, §8 Join page: the host browser's newest player is the host player. It only decides who
      # sees the add-bot row; the bots route still checks the cookie.
      @game.update!(host_player_id: @player.id) if host?(@game)
      cookies.encrypted[:player_token] = {value: @player.session_token, httponly: true, same_site: :lax}
      track_event("player_joined", player_count: @game.players.count, is_creator: host?(@game), mode: @game.mode, hide_scores: @game.hide_scores, deck_levels: @game.deck_levels)
      redirect_to game_controller_path(@game.code)
    else
      # Another join may have committed since the before_action loaded them.
      set_color_owners
      set_free_colors
      @player.color = color_for_rerender(@player.color)
      render :new, status: :unprocessable_entity
    end
  end

  private

  # A join that loses the race at the (game_id, color) or (game_id, lower(name))
  # index: the winner is committed now, so the validations name what is taken.
  def save_player
    @player.save
  rescue ActiveRecord::RecordNotUnique
    @player.valid?
    @player.errors.add(:color, "has already been taken in this game") if @player.errors.empty?
    false
  end

  def set_game
    @game = Game.find_by!(code: params[:game_code])
  end

  def set_color_owners
    # A fresh query: the association's cache holds the unsaved join, not later ones.
    @color_owners = Player.where(game: @game).index_by(&:color)
  end

  def set_free_colors
    @free_colors = @game.free_colors
  end

  def full? = @free_colors.empty?

  def first_free_color = @free_colors.first

  # A clashed color moves to the next free preset after it, wrapping; a free
  # choice is kept; anything else falls back to the first free color.
  def color_for_rerender(posted)
    return posted if @free_colors.include?(posted)

    index = Player::PRESET_COLORS.index(posted)
    return first_free_color unless index

    @free_colors.find { |hex| Player::PRESET_COLORS.index(hex) > index } || first_free_color
  end

  def player_params
    params.expect(player: [:name, :color])
  end
end
