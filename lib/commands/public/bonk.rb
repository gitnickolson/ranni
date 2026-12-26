# frozen_string_literal: true

module Commands
  module Public
    class Bonk < Command
      NAME = :bonk
      DESCRIPTION = 'Bonk another user'
      PARAMETERS = [{ type: :user, name: :user, required: true, description: 'Choose a user' }].freeze
      CHANCE_TO_DEFLECT = 10.0 / 100.0
      LEVEL_OFFSET = 36
      DIVISOR = 12
      EXPONENT = 2

      private

      def command_action
        return self_bonk_response if event.user.id == event.options['user'].to_i
        return reflect_bonk_response if rand < CHANCE_TO_DEFLECT

        transmitter.response(event:,
                             text: t('commands.public.bonk.default_response',
                                     { bonk_transmitter_mention:, bonk_amount:, bonk_receiver_mention: }))
      end

      def self_bonk_response
        transmitter.response(event:,
                             text: t('commands.public.bonk.self_response',
                                     { bonk_transmitter_mention: }))
      end

      def reflect_bonk_response
        transmitter.response(event:,
                             text: t('commands.public.bonk.reflect_response',
                                     { bonk_receiver_mention:,
                                       bonk_amount: }))
      end

      def bonk_amount
        user_level = levels_repository.find_or_create_by_user_id(user_id: event.user.id)
        rand(1..calculate_max_bonks(user_level))
      end

      def calculate_max_bonks(user_level)
        (((user_level.numeric + LEVEL_OFFSET).to_f / DIVISOR).to_f**EXPONENT).to_int
      end

      def bonk_transmitter_mention
        event.user.mention
      end

      def bonk_receiver_mention
        server_service.member_from(identifier: event.options['user']).mention
      end

      def levels_repository
        @levels_repository ||= Repositories::LevelsRepository.new(server_service:)
      end
    end
  end
end
