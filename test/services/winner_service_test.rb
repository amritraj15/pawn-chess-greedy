# frozen_string_literal: true

require_relative "../domain_test_helper"

class WinnerServiceTest < Minitest::Test
  def test_white_wins_by_reaching_row_zero
    board = Board.new
    board.grid[0][3] = Pawn.new(:white, 0, 3)

    assert_equal :white, WinnerService.new(board).winner
  end

  def test_black_wins_by_reaching_row_seven
    board = Board.new
    board.grid[7][3] = Pawn.new(:black, 7, 3)

    assert_equal :black, WinnerService.new(board).winner
  end

  def test_white_wins_when_black_has_no_pawns_left
    board = Board.new
    board.grid[4][4] = Pawn.new(:white, 4, 4)

    assert_equal :white, WinnerService.new(board).winner
  end

  def test_black_wins_when_white_has_no_pawns_left
    board = Board.new
    board.grid[4][4] = Pawn.new(:black, 4, 4)

    assert_equal :black, WinnerService.new(board).winner
  end

  def test_no_winner_mid_game
    board = Board.initial_board
    assert_nil WinnerService.new(board).winner
  end

  def test_white_win_takes_precedence_when_checked_first
    # Both conditions technically true at once (white on row 0, black wiped
    # out) -- winner should still resolve to a single, consistent value.
    board = Board.new
    board.grid[0][0] = Pawn.new(:white, 0, 0)

    assert_equal :white, WinnerService.new(board).winner
  end

  def test_draw_true_when_color_has_no_legal_moves
    board = Board.new
    board.grid[3][3] = Pawn.new(:black, 3, 3)
    board.grid[4][3] = Pawn.new(:white, 4, 3)

    assert WinnerService.new(board).draw?(:black)
  end

  def test_draw_false_when_a_capture_is_available
    board = Board.new
    board.grid[3][3] = Pawn.new(:black, 3, 3)
    board.grid[4][3] = Pawn.new(:white, 4, 3)
    board.grid[4][4] = Pawn.new(:white, 4, 4)

    refute WinnerService.new(board).draw?(:black)
  end

  def test_draw_false_when_a_forward_square_is_open
    board = Board.new
    board.grid[3][3] = Pawn.new(:black, 3, 3)

    refute WinnerService.new(board).draw?(:black)
  end

  def test_not_a_draw_at_game_start
    board = Board.initial_board
    refute WinnerService.new(board).draw?(:white)
    refute WinnerService.new(board).draw?(:black)
  end
end
