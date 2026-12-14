# frozen_string_literal: true

module Repositories
  class UserStatisticsRepository
    ENTITY = Models::UserStatistic

    def initialize(server_service:)
      @server_service = server_service
    end

    def totals(date: nil, order_by: :message_count)
      columns = %i[message_count voice_time xp_gained text_xp_gained voice_xp_gained]
      sums = columns.map { |column| Sequel.function(:sum, column).as(column) }

      dataset = ENTITY.where(server_id:)
      dataset = dataset.where(date:) if date
      dataset.select(:user_id, *sums).group(:user_id).reverse(order_by).all
    end

    def all_by_year(year:, user_id: nil)
      all(user_id:, date: Date.new(year, 1, 1)..Date.new(year, 12, 31))
    end

    def update_message_count(added_message_count:, user_id:)
      increment(user_id, { message_count: added_message_count })
    end

    def update_voice_time(added_voice_time:, user_id:)
      increment(user_id, { voice_time: added_voice_time })
    end

    def update_gained_text_xp(added_text_xp:, user_id:)
      increment(user_id, { text_xp_gained: added_text_xp, xp_gained: added_text_xp })
    end

    def update_gained_voice_xp(added_voice_xp:, user_id:)
      increment(user_id, { voice_xp_gained: added_voice_xp, xp_gained: added_voice_xp })
    end

    private

    attr_reader :server_service

    def increment(user_id, amounts)
      updates = amounts.to_h do |column, amount|
        [column, Sequel[ENTITY.table_name][column] + amount]
      end

      ENTITY.dataset
            .insert_conflict(target: %i[server_id user_id date], update: updates)
            .insert(server_id:, user_id: user_id.to_s, date: today, **amounts)
    end

    def today
      server_service.now.to_date
    end

    def server_id
      server_service.server.id.to_s
    end
  end
end
