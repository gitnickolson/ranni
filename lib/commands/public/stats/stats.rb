# frozen_string_literal: true

module Commands
  module Public
    module Stats
      class Stats < ParentCommand
        NAME = :stats
        DESCRIPTION = 'Options regarding user statistics'
        SUBCOMMANDS = [Leaderboard].freeze
      end
    end
  end
end
