# frozen_string_literal: true

module Commands
  module Administrator
    module Warning
      class Warning < ParentCommand
        NAME = :warning
        DESCRIPTION = 'Options regarding warnings'
        SUBCOMMANDS = [Add, Remove, List, Commands::Public::Warning::Show].freeze
      end
    end
  end
end
