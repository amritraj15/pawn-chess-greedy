# Pawn Chess Greedy AI

A Ruby on Rails application that simulates a simplified Pawn Chess game where the computer (Black) plays using a Greedy strategy.

The application exposes a web interface where a human player controls the White pawns while the AI evaluates all possible legal moves and selects the move with the highest heuristic score.

---

## Features

- Human vs Computer gameplay
- Greedy AI move selection
- Move validation
- Board serialization
- Winner detection
- Clean service-oriented architecture
- Unit tested domain logic

---

# Technology Stack

- Ruby 3.2+
- Rails 8
- PostgreSQL
- Minitest

---

# Project Architecture

The project follows a layered architecture that separates business logic from Rails controllers.

```
app/
├── controllers/
│   └── games_controller.rb
│
├── models/
│   └── game.rb
│
├── repositories/
│   └── game_repository.rb
│
├── services/
│   ├── board.rb
│   ├── pawn.rb
│   ├── move_service.rb
│   ├── move_validator.rb
│   ├── move_command.rb
│   ├── winner_service.rb
│   ├── game_service.rb
│   └── board_serializer.rb
```

## Responsibilities

### GamesController

Receives HTTP requests and delegates all game logic to service classes.

---

### GameService

Acts as the application service.

Responsibilities:

- Initialize game
- Process player move
- Trigger AI move
- Persist game state

---

### Board

Represents the chess board.

Responsible for:

- Board state
- Piece placement
- Move execution

---

### Pawn

Represents an individual pawn.

Contains pawn-specific behavior.

---

### MoveValidator

Checks whether a move is legal.

Examples:

- Forward movement
- Diagonal capture
- Board boundaries
- Occupied squares

---

### MoveService

Generates all legal moves for a player and executes valid moves.

---

### WinnerService

Determines whether the game has ended.

Checks:

- Pawn reaches opposite end
- No remaining pawns
- No legal moves

---

### BoardSerializer

Converts board objects into a format suitable for persistence or rendering.

---

### GameRepository

Encapsulates database operations.

Keeps persistence logic separate from business logic.

---

# Greedy AI Strategy

The computer evaluates every legal move and assigns a heuristic score.

Example scoring:

```ruby
score = 0

score += 1000 if move.winning_move?
score += 100 if move.capture?
score += move.advance_distance
```

The move with the highest score is selected.

Priority:

1. Winning move
2. Capture opponent pawn
3. Advance as far as possible

This makes the AI deterministic and easy to understand while remaining efficient.

---

# Installation

## Clone repository

```bash
git clone <repository-url>
cd pawn-chess-greedy
```

---

## Install Ruby dependencies

```bash
bundle install
```

---

## Database setup

Create the database:

```bash
bin/rails db:create
```

Run migrations:

```bash
bin/rails db:migrate
```

---

# Running the Application

Start the Rails server:

```bash
bin/rails server
```

or

```bash
rails server
```

Open:

```
http://localhost:3000
```

---

# Running Tests

Run the complete test suite:

```bash
bundle exec rails test
```

Run only domain tests:

```bash
ruby test/run_domain_tests.rb
```

Run a single test file:

```bash
bundle exec rails test test/services/move_service_test.rb
```

---

# Design Decisions

- Service Object pattern keeps controllers thin.
- Repository pattern isolates persistence.
- Domain logic is independent from Rails.
- AI algorithm is encapsulated and easily replaceable.
- Serialization is separated from domain objects.

---

# Future Improvements

- Minimax AI with Alpha-Beta pruning
- Configurable board size
- Difficulty levels
- Move history
- Undo functionality
- Multiplayer mode
- REST API
- WebSocket live gameplay
- Better board visualization

---

# Assumptions

- Only pawns are present.
- White always moves first.
- Black is controlled by the AI.
- Greedy strategy evaluates one move ahead only.
- No en-passant, promotion, or castling.

---

# Project Structure

```
app/
├── controllers/
├── models/
├── repositories/
├── services/
├── views/

test/
├── controllers/
├── models/
├── services/
```

---
