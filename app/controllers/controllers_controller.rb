class ControllersController < ApplicationController
  include AnswersCatchUps

  def show
    @game = Game.find_by!(code: params[:game_code])
    token = cookies.encrypted[:player_token]
    @player = @game.players.find_by!(session_token: token)
    @player.seen!
    answer_catch_up("controller_status" => {partial: "players/controller_status", locals: {player: @player}}) if catch_up?
  end
end
