# frozen_string_literal: true

require_relative "../domain_test_helper"

class GameServiceTest < Minitest::Test
  def test_play_human_move_returns_invalid_for_an_illegal_move
    board = Board.initial_board
    pawn = board.piece_at(7, 0)
    engine = GameService.new(board, :black)

    result = engine.play_human_move(pawn, 5, 0)

    assert_equal :invalid, result
  end

  def test_play_human_move_applies_a_legal_move_and_returns_continue
    board = Board.initial_board
    pawn = board.piece_at(7, 0)
    engine = GameService.new(board, :black)

    result = engine.play_human_move(pawn, 6, 0)

    assert_equal :continue, result
    assert_same pawn, board.piece_at(6, 0)
  end

  def test_play_human_move_returns_white_when_the_move_wins
    board = Board.new
    pawn = Pawn.new(:white, 1, 0)
    board.grid[1][0] = pawn
    engine = GameService.new(board, :black)

    result = engine.play_human_move(pawn, 0, 0)

    assert_equal :white, result
  end

  def test_play_human_move_returns_draw_when_black_has_no_reply
    board = Board.new
    white = Pawn.new(:white, 5, 0)
    board.grid[5][0] = white
    board.grid[3][0] = Pawn.new(:black, 3, 0)
    engine = GameService.new(board, :black)

    result = engine.play_human_move(white, 4, 0)

    assert_equal :draw, result
  end

  def test_play_turn_returns_draw_when_ai_has_no_legal_move
    board = Board.new
    board.grid[3][3] = Pawn.new(:black, 3, 3)
    board.grid[4][3] = Pawn.new(:white, 4, 3)

    result = GameService.new(board, :black).play_turn

    assert_equal :draw, result
  end

  def test_play_turn_applies_a_move_and_returns_continue_when_game_goes_on
    board = Board.initial_board

    result = GameService.new(board, :black).play_turn

    assert_equal :continue, result
    assert_equal 8, board.pawns(:black).size
  end

  def test_play_turn_returns_black_when_the_ai_wins
    board = Board.new
    board.grid[6][3] = Pawn.new(:black, 6, 3)
    board.grid[4][4] = Pawn.new(:white, 4, 4)

    result = GameService.new(board, :black).play_turn

    assert_equal :black, result
  end

  def test_play_turn_with_a_capture_available_does_not_raise
    board = Board.new
    board.grid[3][3] = Pawn.new(:black, 3, 3)
    board.grid[4][2] = Pawn.new(:white, 4, 2)
    board.grid[6][6] = Pawn.new(:white, 6, 6) # keeps white from being wiped out

    result = GameService.new(board, :black).play_turn

    assert_equal :continue, result
  end

  def test_full_exchange_human_moves_then_ai_replies
    board = Board.initial_board
    engine = GameService.new(board, :black)
    pawn = board.piece_at(7, 0)

    human_result = engine.play_human_move(pawn, 6, 0)
    assert_equal :continue, human_result

    ai_result = engine.play_turn
    assert_equal :continue, ai_result
    assert_equal 8, board.pawns(:black).size # relocated, not lost
  end
end
