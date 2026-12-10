class LobbiesController < ApplicationController
  # The public pages (SPEC.md §8, Search engines). /join only redirects.
  skip_before_action :keep_out_of_search_results, only: [:new, :how_to_play]

  def new
  end

  def join
    game = Game.find_by(code: params[:code].to_s.strip.upcase)
    return redirect_to(root_path, alert: "Room not found") unless game

    redirect_to join_game_players_path(game.code)
  end

  def how_to_play
    # only a game code, so the Back link can never point off the site
    code = params[:game].to_s
    @player_screen_path = game_controller_path(code) if code.match?(Game::CODE_FORMAT)
    @back_path = @player_screen_path || root_path
    # the account links' Log in returns to this page, with the room code only when the visit has a valid one
    @return_to = @player_screen_path ? how_to_play_path(game: code) : how_to_play_path
  end
end
