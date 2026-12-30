# frozen_string_literal: true

module Commands
  module Administrator
    module Warning
      class Add < Subcommand
        NAME = :add
        DESCRIPTION = 'Add a warning for a user'
        PARAMETERS = [{ type: :user, name: :user, required: true, description: 'Choose a user' },
                      { type: :string, name: :reason, required: true, description: 'Specifiy a reason' }].freeze
        MAX_REASON_LENGTH = 200

        private

        def command_action
          if event.options['reason'].length > MAX_REASON_LENGTH
            return transmitter.error_response(event:,
                                              text: t('commands.administrator.warning.add.reason_too_long',
                                                      { max_length: MAX_REASON_LENGTH }))
          end

          warnings_repository.create(user_id: event.options['user'], moderator_id: event.user.id,
                                     reason: event.options['reason'].capitalize)
          transmitter.response(event:, text: t('commands.administrator.warning.add.response'))
        end

        def warnings_repository
          @warnings_repository ||= Repositories::WarningsRepository.new(server_service:)
        end
      end
    end
  end
end
