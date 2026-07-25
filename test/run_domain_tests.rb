# frozen_string_literal: true

# Convenience runner: `ruby test/run_domain_tests.rb`. These need no
# Rails/DB boot at all. Game/GamesController tests need a real Rails boot
# and Postgres -- run those with `bin/rails test` instead.
Dir[File.join(__dir__, "services", "*_test.rb")].each { |f| require f }
