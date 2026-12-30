# frozen_string_literal: true

module Commands
  module Administrator
    module Warning
      class Remove < Subcommand
        NAME = :remove
        DESCRIPTION = 'Remove a warning for a user'
        PARAMETERS = [{ type: :integer, name: :id, required: true,
                        description: 'Choose a warning to delete by ID' }].freeze

        private

        def command_action
          warning = warnings_repository.find_by_id(id: event.options['id'])

          if warning.nil?
            return transmitter.response(event:,
                                        text: t('commands.administrator.warning.remove.no_matching_warning'))
          end

          warnings_repository.delete(id: warning.id)
          transmitter.response(event:, text: t('commands.administrator.warning.remove.success_response'))
        end

        def warnings_repository
          @warnings_repository ||= Repositories::WarningsRepository.new(server_service:)
        end
      end
    end
  end
end
