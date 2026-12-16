# frozen_string_literal: true

module Commands
  module Public
    module Stats
      class Leaderboard < Subcommand
        NAME = :leaderboard
        DESCRIPTION = 'Retrieve the user statistics leaderboard for this server'
        PARAMETERS = [
          { type: :string, name: :stat, required: false,
            choices: { 'Messages' => 'message_count', 'Voice time' => 'voice_time', 'Total XP' => 'xp_gained',
                       'Text XP' => 'text_xp_gained', 'Voice XP' => 'voice_xp_gained', 'All' => 'all' },
            description: 'What to rank by. All shows every stat, sorted by messages.' },
          { type: :string, name: :time_range, required: false,
            choices: { 'Daily' => 'daily', 'Weekly' => 'weekly', 'Monthly' => 'monthly',
                       'Yearly' => 'yearly', 'All time' => 'all_time' },
            description: 'Which time period to count.' },
          { type: :string, name: :mode, required: false,
            choices: { 'Relative' => 'relative', 'Fixed' => 'fixed' },
            description: 'For weekly/monthly/yearly: Relative = back from today, Fixed = since period start' }
        ].freeze

        def command_action
          event.channel.start_typing
          transmitter.embed_response(event:, embed_builder: create_embed_builder)
        end

        def create_embed_builder
          embed_builder = builder.new(server_service:, pagination_key:, max_page_items: 10)

          embed_builder.update_fields(fields:)
          embed_builder.add_thumbnail(thumbnail_url: server.icon_url)
          embed_builder.add_title(
            text: "#{t("commands.public.stats.leaderboard.#{filter_stat}")} | #{readable_time_range}"
          )
          embed_builder.change_footer(text: t('commands.public.stats.leaderboard.personal_rank',
                                              { personal_rank: "##{personal_rank}" }),
                                      append_to_default: true)
        end

        def fields
          filtered_statistics.map.with_index(1) do |statistic, rank|
            member = server_service.member_from(identifier: statistic.user_id)

            next if member.nil?

            name = server_service.display_name(user_id: member.user_id.to_i, full: true)
            field.new(name: "#{rank}. #{name}", value: formatted_statistic(statistic))
          end
        end

        def formatted_statistic(statistic)
          values = statistic.values.except(:user_id)
          values = values.slice(filter_stat) unless filter_stat == :all
          values.map { |stat, value| format_stat(stat, value) }.join("\n")
        end

        def format_stat(stat, value)
          formatted = if stat == :voice_time
                        Utility::TimeParser.parse_to_readable_duration(duration: value)
                      else
                        humanize(value)
                      end
          "#{t("commands.public.stats.leaderboard.#{stat}")}: `#{formatted}`"
        end

        def personal_rank
          index = filtered_statistics.find_index { |s| s.user_id == event.user.id.to_s }
          index ? index + 1 : 0
        end

        def filtered_statistics
          order_by = filter_stat == :all ? :message_count : filter_stat
          @filtered_statistics ||= statistics_repository.totals(date: date_range_filter, order_by:)
        end

        def filter_stat
          (event.options['stat'] || 'all').to_sym
        end

        def time_range
          (event.options['time_range'] || 'weekly').to_sym
        end

        def fixed_date_range?
          event.options['mode'] == 'fixed'
        end

        def date_range_filter
          case time_range
          when :daily then today..today
          when :weekly then weekly_range
          when :monthly then monthly_range
          when :yearly then yearly_range
          end
        end

        def weekly_range
          start = fixed_date_range? ? today - (today.cwday - 1) : today - 6
          start..today
        end

        def monthly_range
          start = fixed_date_range? ? Date.new(today.year, today.month, 1) : today.prev_month + 1
          start..today
        end

        def yearly_range
          start = fixed_date_range? ? Date.new(today.year, 1, 1) : today.prev_year + 1
          start..today
        end

        def today
          server_service.now.to_date
        end

        def readable_time_range
          range = date_range_filter
          return t('commands.public.stats.leaderboard.all_time') unless range

          "#{parsed_date(range.begin)} - #{parsed_date(range.end)}"
        end

        def parsed_date(date)
          Utility::TimeParser.parse_to_readable_date(date:, locale: server_service.locale)
        end

        def readable_duration(minutes)
          Utility::TimeParser.parse_to_readable_duration(duration: minutes.to_i * 60)
        end

        def humanize(number)
          Utility::NumberFormatter.humanize(number:, shorten: false)
        end

        def statistics_repository
          @statistics_repository ||= Repositories::UserStatisticsRepository.new(server_service:)
        end
      end
    end
  end
end
