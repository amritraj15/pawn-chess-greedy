# frozen_string_literal: true

# Board, Pawn, MoveCommand, MoveValidator, WinnerService, MoveService,
# GameService, and BoardSerializer have zero ActiveRecord dependency, so
# they're tested here as plain Ruby -- no Rails boot, no database
# connection required.
#
# Game and GamesController DO need Rails/a DB -- those tests use the
# normal test/test_helper.rb instead.
require "minitest/autorun"

app_dir = File.expand_path("../app", __dir__)
require File.join(app_dir, "services", "board")
require File.join(app_dir, "services", "pawn")
require File.join(app_dir, "services", "move_command")
require File.join(app_dir, "services", "move_validator")
require File.join(app_dir, "services", "winner_service")
require File.join(app_dir, "services", "move_service")
require File.join(app_dir, "services", "game_service")
require File.join(app_dir, "services", "board_serializer")
