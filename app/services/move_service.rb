class MoveService

  WIN_SCORE = 100
  CAPTURE_SCORE = 10
  ADVANCE_SCORE = 1

  def initialize(board)
    @board = board
    @validator = MoveValidator.new(board)
  end

  def next_move(color)
    legal_moves = generate_legal_moves(color)

    return nil if legal_moves.empty?

    legal_moves.max_by do |move|
      score(move)
    end
  end

  private

  def generate_legal_moves(color)
    moves = []

    @board.pawns(color).each do |pawn|
      moves.concat(@validator.valid_moves(pawn))
    end

    moves
  end

  def score(move)
    score = 0

    score += WIN_SCORE if move.winning_move?
    score += CAPTURE_SCORE if move.capture?
    score += ADVANCE_SCORE * move.advance_distance

    score
  end
end
