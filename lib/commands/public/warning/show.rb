# frozen_string_literal: true

module Commands
  module Public
    module Warning
      class Show < Subcommand
        NAME = :show
        DESCRIPTION = 'Retrieve a list of your warnings'
        MAX_PAGE_ITEMS = 15

        private

        def command_action
          embed_builder = create_embed_builder
          transmitter.embed_response(event:, embed_builder:, ephemeral: true)
        end

        def create_embed_builder
          embed_builder = builder.new(server_service:, pagination_key:, max_page_items: MAX_PAGE_ITEMS)
          embed_builder.update_fields(fields:)
          embed_builder.add_title(text: t('commands.public.warning.show.list_title'))
          embed_builder.change_footer(
            text: t('commands.public.warning.show.list_length', { warnings_count: warnings.length }),
            append_to_default: true
          )
        end

        def fields
          warnings.map do |warning|
            target_member = server_service.member_from(identifier: warning.user_id)
            moderator_member = server_service.member_from(identifier: warning.moderator_id)

            field.new(name: t('commands.public.warning.show.list_entry_title',
                              { target_user: display_name(target_member), date: parsed_date(warning.date) }),
                      value: "**ID: #{warning.id}** | #{t('commands.public.warning.show.issued_by',
                                                          { moderator_user: display_name(moderator_member) })}\n" \
              "#{warning.reason}\n")
          end
        end

        def parsed_date(date)
          Utility::TimeParser.parse_to_readable_date(date:, locale: server_service.locale)
        end

        def display_name(member)
          server_service.display_name(user_id: member.id)
        end

        def warnings
          @warnings ||= warnings_repository.all(user_id: event.user.id)
        end

        def warnings_repository
          @warnings_repository ||= Repositories::WarningsRepository.new(server_service:)
        end
      end
    end
  end
end
