require "test_helper"

class GamesControllerTest < ActionDispatch::IntegrationTest
  test "create starts a new game with white to move and 8 pawns each side" do
    post games_path

    game = Game.last
    assert_redirected_to game_path(game)
    assert game.in_progress?
    assert game.white?

    board = BoardSerializer.deserialize(game.board_state)
    assert_equal 8, board.pawns(:white).size
    assert_equal 8, board.pawns(:black).size
  end

  test "show renders the board for an existing game" do
    game = create_game!

    get game_path(game)

    assert_response :success
  end

  test "a fresh game is immediately the human's (white's) turn to move" do
    game = create_game!
    assert game.in_progress?
    assert game.white?
  end

  test "move rejects moving a nonexistent pawn" do
    game = create_game!

    post move_game_path(game), params: { from_row: 4, from_col: 4, to_row: 3, to_col: 4 }

    assert_redirected_to game_path(game)
    follow_redirect!
    assert_match(/No pawn found/, response.body)
  end

  test "move rejects moving a black pawn" do
    game = create_game!

    post move_game_path(game), params: { from_row: 0, from_col: 0, to_row: 1, to_col: 0 }

    assert_redirected_to game_path(game)
    follow_redirect!
    assert_match(/You can only move white pawns/, response.body)
  end

  test "move rejects an illegal move (double step)" do
    game = create_game!

    post move_game_path(game), params: { from_row: 7, from_col: 0, to_row: 5, to_col: 0 }

    assert_redirected_to game_path(game)
    follow_redirect!
    assert_match(/Invalid move./, response.body)
  end

  test "a legal move is applied and the computer replies without raising" do
    game = create_game!

    post move_game_path(game), params: { from_row: 7, from_col: 0, to_row: 6, to_col: 0 }

    assert_redirected_to game_path(game)
    game.reload
    board = BoardSerializer.deserialize(game.board_state)

    assert_nil board.piece_at(7, 0)
    assert game.white?
    assert_equal 8, board.pawns(:black).size
  end

  test "winning move completes the game without raising and records the winner" do
    game = create_game!(
      board_state: board_state_with([ { color: :white, row: 1, column: 0 } ])
    )

    post move_game_path(game), params: { from_row: 1, from_col: 0, to_row: 0, to_col: 0 }

    assert_redirected_to game_path(game)
    game.reload
    assert game.completed?
    assert game.winner_white?
  end

  test "a move that ends in a draw completes the game without raising" do
    # White moves to directly block black's only forward square, with no
    # diagonal capture available to black -- should end the game as a draw.
    game = create_game!(
      board_state: board_state_with(
        [
          { color: :white, row: 5, column: 0 },
          { color: :black, row: 3, column: 0 }
        ]
      )
    )

    post move_game_path(game), params: { from_row: 5, from_col: 0, to_row: 4, to_col: 0 }

    assert_redirected_to game_path(game)
    game.reload
    assert game.completed?
  end

  # The full game state must survive independently of any particular
  # request/process -- this is the persistence/resume requirement. Loading
  # the same game_id in a fresh request should reflect exactly what was
  # last saved.
  test "game state persists and resumes correctly across separate requests" do
    game = create_game!
    post move_game_path(game), params: { from_row: 7, from_col: 0, to_row: 6, to_col: 0 }

    get game_path(game)
    assert_response :success

    reloaded = Game.find(game.id)
    board = BoardSerializer.deserialize(reloaded.board_state)
    assert_nil board.piece_at(7, 0)
  end

  private

  def create_game!(board_state: nil)
    Game.create!(
      status: :in_progress,
      current_turn: :white,
      board_state: board_state || BoardSerializer.serialize(Board.initial_board)
    )
  end

  def board_state_with(pawns)
    grid = Array.new(8) { Array.new(8) }
    pawns.each { |p| grid[p[:row]][p[:column]] = p }
    grid
  end
end
