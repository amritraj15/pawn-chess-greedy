# frozen_string_literal: true

require_relative "../domain_test_helper"

class BoardTest < Minitest::Test
  def test_initial_board_has_eight_pawns_each_side
    board = Board.initial_board
    assert_equal 8, board.pawns(:white).size
    assert_equal 8, board.pawns(:black).size
  end

  def test_white_starts_on_row_7_black_on_row_0
    board = Board.initial_board
    assert board.pawns(:white).all? { |p| p.row == 7 }
    assert board.pawns(:black).all? { |p| p.row == 0 }
  end

  def test_move_piece_relocates_and_updates_pawn_coordinates
    board = Board.initial_board
    pawn = board.piece_at(7, 0)

    board.move_piece(7, 0, 6, 0)

    assert_nil board.piece_at(7, 0)
    assert_same pawn, board.piece_at(6, 0)
    assert_equal [ 6, 0 ], pawn.position
  end

  def test_move_piece_is_a_no_op_when_source_square_is_empty
    board = Board.new
    board.move_piece(3, 3, 2, 3)
    assert_nil board.piece_at(2, 3)
  end

  def test_remove_piece_clears_the_square_and_returns_the_removed_pawn
    board = Board.initial_board
    pawn = board.piece_at(7, 0)

    removed = board.remove_piece(7, 0)

    assert_same pawn, removed
    assert_nil board.piece_at(7, 0)
  end

  def test_empty_is_true_only_for_unoccupied_squares
    board = Board.initial_board
    refute board.empty?(7, 0)
    assert board.empty?(4, 4)
  end

  def test_enemy_is_true_only_for_opposite_color_occupant
    board = Board.initial_board
    refute board.enemy?(7, 0, :white)
    assert board.enemy?(0, 0, :white)
    refute board.enemy?(4, 4, :white)
  end

  def test_inside_rejects_out_of_range_coordinates
    board = Board.initial_board
    assert board.inside?(0, 0)
    assert board.inside?(7, 7)
    refute board.inside?(-1, 0)
    refute board.inside?(0, 8)
  end

  def test_piece_at_returns_nil_for_off_board_coordinates_instead_of_raising
    board = Board.initial_board
    assert_nil board.piece_at(-1, 0)
    assert_nil board.piece_at(8, 0)
  end

  def test_pawns_filters_by_color
    board = Board.initial_board
    assert(board.pawns(:white).all? { |p| p.color.to_sym == :white })
    assert(board.pawns(:black).all? { |p| p.color.to_sym == :black })
  end
end

class PawnTest < Minitest::Test
  def test_position_returns_row_and_column
    pawn = Pawn.new(:white, 6, 3)
    assert_equal [ 6, 3 ], pawn.position
  end
end
