# frozen_string_literal: true

module Features
  module Leveling
    class MessageListener
      class << self
        def call(bot:, text_leveling_manager:)
          bot.message do |event|
            next if event.user.bot_account?
            next if event.server.nil?

            update_user_statistics(bot, event)

            text_leveling_manager.handle_message(
              user_id: event.user.id,
              message_length: event.message.content.length,
              server_id: event.server.id
            )
          end
        end

        private

        def update_user_statistics(bot, event)
          server_service = Utility::ServerService.new(bot:, server_id: event.server.id)
          statistics_repository = Repositories::UserStatisticsRepository.new(server_service:)
          statistics_repository.update_message_count(added_message_count: 1, user_id: event.user.id)
        end
      end
    end
  end
end
