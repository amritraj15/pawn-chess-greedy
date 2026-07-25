require "test_helper"

class GameTest < ActiveSupport::TestCase
  test "requires board_state" do
    game = Game.new(status: :in_progress, current_turn: :white)
    refute game.valid?
    assert_includes game.errors[:board_state], "can't be blank"
  end

  test "valid with a board_state" do
    game = Game.new(
      status: :in_progress,
      current_turn: :white,
      board_state: BoardSerializer.serialize(Board.initial_board)
    )
    assert game.valid?
  end

  test "winner can be persisted once the game completes" do
    game = Game.create!(
      status: :in_progress,
      current_turn: :white,
      board_state: BoardSerializer.serialize(Board.initial_board)
    )

    game.update!(status: :completed, winner: :white)

    assert game.completed?
    assert game.winner_white?
  end

  test "winner enum is prefixed so it doesn't collide with current_turn's white?/black?" do
    game = Game.new(current_turn: :black, winner: :white)
    assert game.black?
    assert game.winner_white?
  end
end
