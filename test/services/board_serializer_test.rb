# frozen_string_literal: true

require "json"
require_relative "../domain_test_helper"

class BoardSerializerTest < Minitest::Test
  def test_serialize_produces_a_grid_shaped_array
    board = Board.initial_board
    serialized = BoardSerializer.serialize(board)

    assert_equal 8, serialized.size
    assert(serialized.all? { |row| row.size == 8 })
  end

  def test_serialize_captures_pawn_color_and_position
    board = Board.new
    board.grid[3][3] = Pawn.new(:white, 3, 3)
    serialized = BoardSerializer.serialize(board)

    cell = serialized[3][3]
    assert_equal :white, cell[:color]
    assert_equal 3, cell[:row]
    assert_equal 3, cell[:column]
  end

  def test_serialize_leaves_empty_squares_nil
    board = Board.new
    serialized = BoardSerializer.serialize(board)

    assert(serialized.flatten.all?(&:nil?))
  end

  def test_deserialize_reconstructs_an_equivalent_board
    original = Board.initial_board
    serialized = BoardSerializer.serialize(original)

    restored = BoardSerializer.deserialize(serialized)

    assert_equal original.pawns(:white).size, restored.pawns(:white).size
    assert_equal original.pawns(:black).size, restored.pawns(:black).size
    assert_equal original.pawns(:white).map(&:position).sort,
                 restored.pawns(:white).map(&:position).sort
  end

  def test_round_trip_survives_string_keyed_json_like_input
    # ActiveRecord round-trips a jsonb/json column with string keys, not
    # symbols -- deserialize needs to handle both.
    board = Board.new
    board.grid[2][5] = Pawn.new(:black, 2, 5)
    serialized = BoardSerializer.serialize(board)
    json_like = JSON.parse(serialized.to_json)

    restored = BoardSerializer.deserialize(json_like)
    pawn = restored.piece_at(2, 5)

    refute_nil pawn
    assert_equal :black, pawn.color
    assert_equal [ 2, 5 ], pawn.position
  end

  def test_serialize_then_deserialize_round_trip_is_idempotent
    original = Board.initial_board
    twice = BoardSerializer.deserialize(
      BoardSerializer.serialize(
        BoardSerializer.deserialize(BoardSerializer.serialize(original))
      )
    )

    assert_equal original.pawns(:white).map(&:position).sort,
                 twice.pawns(:white).map(&:position).sort
  end
end
