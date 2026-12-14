# frozen_string_literal: true

module Repositories
  class UserStatisticsRepository
    ENTITY = Models::UserStatistic
    SPECIFIERS = %i[all_time daily weekly monthly yearly].freeze

    def initialize(server_service:)
      @server_service = server_service
    end

    def all(date: nil, user_id: nil)
      filter = { server_id: }
      filter[:date] = date if date
      filter[:user_id] = user_id.to_s if user_id
      ENTITY.where(filter).all
    end

    def all_by_year(year:, user_id: nil)
      all(user_id:, date: Date.new(year, 1, 1)..Date.new(year, 12, 31))
    end

    def all_by_specifier(specifier: :all_time, user_id: nil, strict: false)
      ranges = {
        all_time: nil,
        daily: today,
        weekly: weekly_range(strict),
        monthly: monthly_range(strict),
        yearly: yearly_range(strict)
      }
      date = ranges.fetch(specifier) { raise ArgumentError, "Invalid specifier: #{specifier}" }

      all(date:, user_id:)
    end

    def update_message_count(added_message_count:, user_id:)
      increment(:message_count, added_message_count, user_id)
    end

    def update_voice_time(added_voice_time:, user_id:)
      increment(:voice_time, added_voice_time, user_id)
    end

    def update_gained_text_xp(added_text_xp:, user_id:)
      increment(:text_xp_gained, added_text_xp, user_id)
    end

    def update_gained_voice_xp(added_voice_xp:, user_id:)
      increment(:voice_xp_gained, added_voice_xp, user_id)
    end

    private

    attr_reader :server_service

    def weekly_range(strict)
      start = strict ? today - (today.cwday - 1) : today - 6
      start..today
    end

    def monthly_range(strict)
      start = strict ? Date.new(today.year, today.month, 1) : (today << 1) + 1
      start..today
    end

    def yearly_range(strict)
      start = strict ? Date.new(today.year, 1, 1) : (today << 12) + 1
      start..today
    end

    def increment(column, amount, user_id)
      ENTITY.dataset.insert_conflict(
        target: %i[server_id user_id date],
        update: { column => Sequel[ENTITY.table_name][column] + amount }
      ).insert(server_id:, user_id: user_id.to_s, date: today, column => amount)
    end

    def today
      server_service.now.to_date
    end

    def server_id
      server_service.server.id.to_s
    end
  end
end
