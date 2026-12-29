# frozen_string_literal: true

module Commands
  module Administrator
    class Purge < Command
      NAME = :purge
      DESCRIPTION = 'Delete a specified number of messages'
      PARAMETERS = [{ type: :integer, name: :amount, required: true,
                      description: 'Enter the number of messages to be deleted' },
                    { type: :user, name: :user, required: false, description: 'Choose a user' }].freeze
      MIN_MESSAGE_DELETIONS = 2
      MAX_MESSAGE_DELETIONS = 100
      BULK_DELETE_MAX_AGE = (14 * 24 * 60 * 60) - 60

      private

      def command_action
        event.defer(ephemeral: true)
        deleted_amount = delete_messages

        event.edit_response(content: t('commands.administrator.purge.response', { amount: deleted_amount }))
      end

      def delete_messages
        amount = [event.options['amount'].to_i, MAX_MESSAGE_DELETIONS].min
        return 0 if amount < MIN_MESSAGE_DELETIONS

        user_id = event.options['user']&.to_i
        cutoff = Time.now - BULK_DELETE_MAX_AGE

        event.channel.prune(amount) do |message|
          message.timestamp > cutoff && (user_id.nil? || message.author.id == user_id)
        end
      end
    end
  end
end
