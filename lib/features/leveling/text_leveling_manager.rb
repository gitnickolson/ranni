# frozen_string_literal: true

module Features
  module Leveling
    class TextLevelingManager
      COOLDOWN_LENGTH = 17

      def initialize(bot:)
        @bot = bot
        @cooldown_list = []
        @cooldown_mutex = Mutex.new
      end

      def handle_message(user_id:, message_length:, server_id:)
        server_service = Utility::ServerService.new(bot:, server_id:)

        return unless server_service.text_leveling_enabled?
        return if user_on_cooldown?(user_id, server_service)

        update_user_level(user_id, message_length, server_service)
        start_cooldown_for_user(user_id, server_service)
      end

      private

      attr_reader :bot, :cooldown_list, :cooldown_mutex

      def update_user_level(user_id, message_length, server_service)
        levels_repository = Repositories::LevelsRepository.new(server_service:)
        previous_level = levels_repository.find_or_create_by_user_id(user_id:)

        gained_xp = calculate_experience_points(previous_level, message_length)
        updated_level = levels_repository.update_xp(user_id:, experience_points: gained_xp)

        update_user_statistics(user_id, gained_xp, server_service)

        return unless updated_level.numeric > previous_level.numeric

        level_up_manager = LevelUpManager.new(server_service:)
        level_up_manager.call(updated_level:)
      end

      def user_on_cooldown?(user_id, server_service)
        cooldown_mutex.synchronize { cooldown_list.include?("#{server_service.server_id}:#{user_id}") }
      end

      def start_cooldown_for_user(user_id, server_service)
        server_id = server_service.server_id

        cooldown_mutex.synchronize do
          cooldown_list << "#{server_id}:#{user_id}"
        end

        Thread.new do
          sleep COOLDOWN_LENGTH
          cooldown_mutex.synchronize do
            cooldown_list.delete("#{server_id}:#{user_id}")
          end
        end
      end

      def calculate_experience_points(level, message_length)
        random_xp_amount(message_length) * level.multiplier
      end

      def random_xp_amount(message_length)
        return rand(15...40) if message_length < 150
        return rand(20...60) if message_length < 300

        rand(40...80)
      end

      def update_user_statistics(user_id, gained_xp, server_service)
        statistics_repository = Repositories::UserStatisticsRepository.new(server_service:)
        statistics_repository.update_gained_text_xp(added_text_xp: gained_xp, user_id:)
      end
    end
  end
end
