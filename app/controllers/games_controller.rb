class GamesController < ApplicationController
  before_action :load_game, only: [ :show, :move ]

  def create
    board = Board.initial_board

    @game = Game.create!(
      status: :in_progress,
      current_turn: :white,
      board_state: BoardSerializer.serialize(board)
    )

    redirect_to game_path(@game)
  end

  def show
    @board = board
  end

  def move
    pawn = board.piece_at(move_params[:from_row], move_params[:from_col])

    return redirect_alerts("No pawn found.") unless pawn
    return redirect_alerts("You can only move white pawns.") unless pawn.color.to_sym == :white

    result = game_service.play_human_move(
      pawn,
      move_params[:to_row],
      move_params[:to_col]
    )

    return redirect_alerts("Invalid move.") if result == :invalid

    persist(result)

    return redirect_with_result(result) unless result == :continue

    # Computer's turn
    result = game_service.play_turn

    persist(result)

    redirect_with_result(result)
  end

  private

  attr_reader :repository

  def load_game
    @repository = GameRepository.new
    @game = @repository.find(params[:id])
  end

  def notice_for(result)
    case result
    when :white then "White Wins"
    when :black then "Black Wins"
    when :draw  then "Draw"
    else "Move completed"
    end
  end

  def move_params
    params.permit(
      :from_row,
      :from_col,
      :to_row,
      :to_col
    ).transform_values(&:to_i)
  end

  def board
    @board ||= repository.load_board(@game)
  end

  def game_service
    @game_service ||= GameService.new(board, :black)
  end

  def persist(result)
    repository.save_board(@game, board)
    repository.update_game(@game, result)
  end

  def redirect_alerts(message)
    redirect_to game_path(@game), alert: message
  end

  def redirect_with_result(result)
    redirect_to game_path(@game), notice: notice_for(result)
  end
end
