class PlayersController < ApplicationController
  include CreatesRooms

  before_action :set_game
  before_action :set_color_owners, :set_free_colors, only: [:new, :join, :create, :continue]
  helper_method :full?, :existing_player
  RATE_LIMIT_MESSAGE = "Too many join attempts. Try again in a minute."
  # SPEC §5, Rate limits: Continue counts with joins, one limit.
  # The join page's GET counts only when it joins straight in (Accounts, Joining straight in). After the
  # before_actions above, which straight_in? reads.
  rate_limit to: 20, within: 1.minute, only: [:create, :continue, :join], if: -> { action_name != "join" || straight_in? }, with: -> {
    @player = fresh_player
    flash.now[:alert] = RATE_LIMIT_MESSAGE
    render :new, status: :too_many_requests
  }

  # SPEC, Accounts, Joining straight in: a User with a name and preferred colors joins on opening the page, as
  # create would; a refused join shows the page. With no preferred color free the player picks one, or meets
  # the full room.
  def join
    @player = fresh_player
    return render :new unless straight_in?
    return refuse_started unless @game.waiting?

    color = preferred_free_color
    return render :new unless color

    join_room({name: current_user.last_player_name, color: color}, auto: true)
  end

  def new
    @player = fresh_player
  end

  # SPEC, Accounts, Claim profile: this browser takes the Player its User already has in the room, in any
  # status. It adds no player, so the cap and the late-join block do not apply. Anyone else gets the join page.
  def continue
    player = existing_player
    return refuse_with_join_page unless player

    cookies.encrypted[:player_token] = {value: player.session_token, httponly: true, same_site: :lax}
    redirect_to game_controller_path(@game.code), status: :see_other
  end

  def create
    return refuse_with_join_page if existing_player

    return refuse_started unless @game.waiting?

    join_room(player_params, auto: false)
  end

  private

  STARTED_MESSAGE = "This game has already started."

  # The one join, from the form (create) and from the join page's GET (auto): the same checks, indexes and writes.
  def join_room(attributes, auto:)
    @player = @game.players.build(attributes)
    @player.user_id = current_user&.id
    if save_player
      current_user&.update!(last_player_name: @player.name)
      if @game.host_player_id == @player.id
        # SPEC, TV screen > Who hosts it: save_join made this the host of a room created on a TV, whose own browser
        # sends no event, so this one sends the room's.
        host_room(@game)
        track_game_created(@game, bot_level: "none", created_from: "tv")
      elsif host?(@game)
        # SPEC.md, §8 Join page: the host browser's newest player is the host player. It only decides who
        # sees the add-bot row; the bots route still checks the cookie.
        @game.update!(host_player_id: @player.id)
      end
      cookies.encrypted[:player_token] = {value: @player.session_token, httponly: true, same_site: :lax}
      track_event("player_joined", player_count: @game.players.count, is_creator: host?(@game), mode: @game.mode, hide_scores: @game.hide_scores, deck_levels: @game.deck_levels, win_by_two: @game.win_by_two, auto: auto)
      redirect_to game_controller_path(@game.code)
    else
      # The User's own join from another browser may have committed a moment ago (the unique user index).
      return refuse_with_join_page if existing_player

      # Another join may have committed since the before_action loaded them.
      set_color_owners
      set_free_colors
      @player.color = color_for_rerender(@player.color)
      render :new, status: :unprocessable_entity
    end
  end

  # Who joins on opening the join page: a logged-in User with a name and a preferred color and no Player in the
  # room. Never a browser loading the page ahead of time (Turbo's hover prefetch sends X-Sec-Purpose).
  def straight_in?
    return false unless current_user&.last_player_name.present? && current_user.preferred_colors.any?

    !prefetch? && !existing_player
  end

  def prefetch?
    [request.headers["Sec-Purpose"], request.headers["X-Sec-Purpose"]].any? { |purpose| purpose.to_s.include?("prefetch") }
  end

  # A started room takes no new player. The form's POST goes back to the join page; the join action is that page.
  def refuse_started
    return redirect_to(join_game_players_path(@game.code), alert: STARTED_MESSAGE) if action_name == "create"

    flash.now[:alert] = STARTED_MESSAGE
    render :new, status: :unprocessable_content
  end

  # The name comes prefilled from the logged-in User's last one (SPEC, Accounts, Where an account shows).
  def fresh_player = Player.new(color: first_free_color, name: current_user&.last_player_name)

  # The Player the logged-in User already has in this room: one account is one player in a room (SPEC §4).
  # Never memoized: a join at the same moment can add it.
  def existing_player
    @game.players.find_by(user_id: current_user.id) if current_user
  end

  # The join page back, which shows Continue when the User is in the room, and changes nothing.
  def refuse_with_join_page
    @player = fresh_player
    render :new, status: :unprocessable_content
  end

  # A join that loses the race at the (game_id, color) or (game_id, lower(name))
  # index: the winner is committed now, so the validations name what is taken.
  def save_player
    @game.save_join(@player)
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

  # The first of the logged-in User's preferred colors still free, else the first free preset (SPEC §8 Join page).
  def first_free_color = preferred_free_color || @free_colors.first

  def preferred_free_color = current_user&.first_preferred_among(@free_colors)

  # A clashed color moves to the first preferred color still free, else the next free preset after it,
  # wrapping; a free choice is kept; anything else falls back to the first free color.
  def color_for_rerender(posted)
    return posted if @free_colors.include?(posted)
    return preferred_free_color if preferred_free_color

    index = Player::PRESET_COLORS.index(posted)
    return first_free_color unless index

    @free_colors.find { |hex| Player::PRESET_COLORS.index(hex) > index } || first_free_color
  end

  def player_params
    params.expect(player: [:name, :color])
  end
end
