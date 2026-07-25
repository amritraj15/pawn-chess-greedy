# frozen_string_literal: true

require_relative "../domain_test_helper"

class MoveValidatorTest < Minitest::Test
  def test_single_step_forward_onto_empty_square_is_legal
    board = Board.initial_board
    pawn = board.piece_at(7, 0)
    move = MoveCommand.new(pawn, 6, 0)

    assert MoveValidator.new(board).legal?(move)
  end

  def test_double_step_is_illegal
    board = Board.initial_board
    pawn = board.piece_at(7, 0)
    move = MoveCommand.new(pawn, 5, 0)

    refute MoveValidator.new(board).legal?(move)
  end

  def test_sideways_move_is_illegal
    board = Board.initial_board
    pawn = board.piece_at(7, 0)
    move = MoveCommand.new(pawn, 7, 1)

    refute MoveValidator.new(board).legal?(move)
  end

  def test_backward_move_is_illegal
    board = Board.new
    pawn = Pawn.new(:white, 4, 4)
    board.grid[4][4] = pawn
    move = MoveCommand.new(pawn, 5, 4) # white moving toward row 7 is backward

    refute MoveValidator.new(board).legal?(move)
  end

  def test_forward_move_onto_occupied_square_is_illegal
    board = Board.new
    white = Pawn.new(:white, 4, 0)
    black = Pawn.new(:black, 3, 0)
    board.grid[4][0] = white
    board.grid[3][0] = black
    move = MoveCommand.new(white, 3, 0)

    refute MoveValidator.new(board).legal?(move)
  end

  def test_diagonal_move_onto_empty_square_is_illegal
    board = Board.initial_board
    pawn = board.piece_at(7, 0)
    move = MoveCommand.new(pawn, 6, 1)

    refute MoveValidator.new(board).legal?(move)
  end

  def test_diagonal_move_onto_opponent_pawn_is_a_legal_capture
    board = Board.new
    white = Pawn.new(:white, 3, 3)
    black = Pawn.new(:black, 2, 4)
    board.grid[3][3] = white
    board.grid[2][4] = black
    move = MoveCommand.new(white, 2, 4)

    assert MoveValidator.new(board).legal?(move)
  end

  def test_diagonal_move_onto_own_pawn_is_illegal
    board = Board.new
    white = Pawn.new(:white, 3, 3)
    other_white = Pawn.new(:white, 2, 4)
    board.grid[3][3] = white
    board.grid[2][4] = other_white
    move = MoveCommand.new(white, 2, 4)

    refute MoveValidator.new(board).legal?(move)
  end

  def test_diagonal_two_columns_over_is_illegal
    board = Board.new
    white = Pawn.new(:white, 3, 3)
    black = Pawn.new(:black, 2, 5)
    board.grid[3][3] = white
    board.grid[2][5] = black
    move = MoveCommand.new(white, 2, 5)

    refute MoveValidator.new(board).legal?(move)
  end

  def test_move_off_the_board_is_illegal
    board = Board.new
    pawn = Pawn.new(:black, 7, 7)
    board.grid[7][7] = pawn
    move = MoveCommand.new(pawn, 8, 7)

    refute MoveValidator.new(board).legal?(move)
  end

  def test_stale_move_is_illegal_once_the_pawn_has_moved
    board = Board.initial_board
    pawn = board.piece_at(7, 0)
    move = MoveCommand.new(pawn, 6, 0)
    board.move_piece(7, 0, 6, 0)

    refute MoveValidator.new(board).legal?(move)
  end

  def test_execute_moves_the_pawn
    board = Board.initial_board
    pawn = board.piece_at(7, 0)
    move = MoveCommand.new(pawn, 6, 0)

    MoveValidator.new(board).execute(move)

    assert_nil board.piece_at(7, 0)
    assert_same pawn, board.piece_at(6, 0)
  end

  def test_execute_removes_the_captured_pawn
    board = Board.new
    white = Pawn.new(:white, 3, 3)
    black = Pawn.new(:black, 2, 4)
    board.grid[3][3] = white
    board.grid[2][4] = black
    move = MoveCommand.new(white, 2, 4, true)

    MoveValidator.new(board).execute(move)

    assert_equal 0, board.pawns(:black).size
    assert_same white, board.piece_at(2, 4)
  end

  def test_execute_raises_on_an_illegal_move
    board = Board.initial_board
    pawn = board.piece_at(7, 0)
    illegal_move = MoveCommand.new(pawn, 5, 0)

    assert_raises(RuntimeError) { MoveValidator.new(board).execute(illegal_move) }
  end

  def test_valid_moves_for_color_at_game_start_is_eight_forward_moves_only
    board = Board.initial_board
    moves = MoveValidator.new(board).valid_moves_for_color(:white)

    assert_equal 8, moves.size
    assert moves.none?(&:capture?)
  end

  def test_valid_moves_includes_available_diagonal_captures
    board = Board.new
    white = Pawn.new(:white, 3, 3)
    black = Pawn.new(:black, 2, 4)
    board.grid[3][3] = white
    board.grid[2][4] = black

    moves = MoveValidator.new(board).valid_moves_for_color(:white)

    assert(moves.any? { |m| m.capture? && m.to_row == 2 && m.to_col == 4 })
  end

  def test_valid_moves_is_callable_directly_for_a_single_pawn
    board = Board.initial_board
    pawn = board.piece_at(7, 0)

    moves = MoveValidator.new(board).valid_moves(pawn)

    assert_equal 1, moves.size
    assert_equal [ 6, 0 ], [ moves.first.to_row, moves.first.to_col ]
  end

  def test_valid_moves_for_a_pawn_pinned_against_the_edge_excludes_off_board_diagonal
    board = Board.new
    pawn = Pawn.new(:white, 3, 0) # column 0: only one diagonal exists
    black = Pawn.new(:black, 2, 1)
    board.grid[3][0] = pawn
    board.grid[2][1] = black

    moves = MoveValidator.new(board).valid_moves(pawn)

    assert_equal 2, moves.size # forward + the one in-bounds capture
    refute(moves.any? { |m| m.to_col == -1 })
  end
end
