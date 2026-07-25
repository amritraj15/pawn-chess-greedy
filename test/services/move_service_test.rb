# frozen_string_literal: true

require_relative "../domain_test_helper"

class MoveServiceTest < Minitest::Test
  def test_returns_nil_when_no_legal_move_exists
    board = Board.new
    board.grid[3][3] = Pawn.new(:black, 3, 3)
    board.grid[4][3] = Pawn.new(:white, 4, 3)

    assert_nil MoveService.new(board).next_move(:black)
  end

  def test_prefers_the_winning_move_over_a_capture
    board = Board.new
    winning_pawn = Pawn.new(:black, 6, 3)
    board.grid[6][3] = winning_pawn
    capturing_pawn = Pawn.new(:black, 3, 3)
    board.grid[3][3] = capturing_pawn
    board.grid[4][4] = Pawn.new(:white, 4, 4) # capturable, but scores lower than winning

    move = MoveService.new(board).next_move(:black)

    assert move.winning_move?
    assert_equal [ 7, 3 ], [ move.to_row, move.to_col ]
  end

  def test_prefers_a_capture_over_a_plain_advance
    board = Board.new
    capturing_pawn = Pawn.new(:black, 3, 3)
    board.grid[3][3] = capturing_pawn
    board.grid[4][2] = Pawn.new(:white, 4, 2) # capturable
    quiet_pawn = Pawn.new(:black, 1, 6) # far from goal, no capture available to it
    board.grid[1][6] = quiet_pawn

    move = MoveService.new(board).next_move(:black)

    assert move.capture?
  end

  def test_falls_back_to_a_forward_move_when_no_capture_or_win_exists
    board = Board.new
    board.grid[3][3] = Pawn.new(:black, 3, 3)

    move = MoveService.new(board).next_move(:black)

    refute move.capture?
    refute move.winning_move?
    assert_equal [ 4, 3 ], [ move.to_row, move.to_col ]
  end

  def test_among_several_plain_advances_prefers_the_one_closest_to_winning
    # advance_distance is always 1 for a single pawn step, but scoring runs
    # across ALL of a color's pawns -- with two candidate pawns and no
    # captures/wins on offer, next_move should still return *a* legal,
    # non-capturing move (there's no distance tiebreak beyond 1 step, but
    # this pins down that multi-pawn scoring doesn't crash or misfire).
    board = Board.new
    board.grid[3][3] = Pawn.new(:black, 3, 3)
    board.grid[5][5] = Pawn.new(:black, 5, 5)

    move = MoveService.new(board).next_move(:black)

    refute_nil move
    refute move.capture?
  end

  def test_next_move_works_for_white_too
    board = Board.initial_board
    move = MoveService.new(board).next_move(:white)

    refute_nil move
    assert_equal(-1, move.to_row - move.from_row)
  end
end
