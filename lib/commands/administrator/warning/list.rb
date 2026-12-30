# frozen_string_literal: true

module Commands
  module Administrator
    module Warning
      class List < Subcommand
        NAME = :list
        DESCRIPTION = 'Retrieve a list of all warnings'
        PARAMETERS = [
          { type: :user, name: :user, required: false,
            description: 'Choose a user to filter by' },
          { type: :string, name: :include_all, required: false,
            choices: { '✅' => 'true', '❌' => 'false' },
            description: 'Should left users be included (represented by ID instead of display name)?' }
        ].freeze
        MAX_PAGE_ITEMS = 15

        private

        def command_action
          embed_builder = create_embed_builder
          transmitter.embed_response(event:, embed_builder:, ephemeral: true)
        end

        def create_embed_builder
          embed_builder = builder.new(server_service:, pagination_key:, max_page_items: MAX_PAGE_ITEMS)
          embed_builder.update_fields(fields:)
          embed_builder.add_title(text: t('commands.administrator.warning.list.list_title',
                                          { server_name: server.name }))
          embed_builder.change_footer(
            text: t('commands.administrator.warning.list.list_length', { warnings_count: warnings.length }),
            append_to_default: true
          )
        end

        def fields
          warnings.filter_map do |warning|
            target_member = server_service.member_from(identifier: warning.user_id)
            moderator_member = server_service.member_from(identifier: warning.moderator_id)

            next if skip_warning?(warning, target_member)

            target_identifier = target_member ? display_name(target_member) : warning.user_id
            moderator_identifier = moderator_member ? display_name(moderator_member) : warning.moderator_id

            field.new(name: t('commands.administrator.warning.list.list_entry_title',
                              { target_user: target_identifier, date: parsed_date(warning.date) }),
                      value: build_field_value(warning, moderator_identifier))
          end
        end

        def build_field_value(warning, moderator_identifier)
          "**ID: #{warning.id}** | " \
            "#{t('commands.administrator.warning.list.issued_by',
                 { moderator_user: moderator_identifier })}\n" \
            "#{warning.reason}\n"
        end

        def skip_warning?(warning, target_member)
          !warning_matches_filter?(warning) && member_not_included?(target_member)
        end

        def warning_matches_filter?(warning)
          warning.user_id == event.options['user']
        end

        def member_not_included?(target_member)
          target_member.nil? && event.options['include_all'] != 'true'
        end

        def parsed_date(date)
          Utility::TimeParser.parse_to_readable_date(date:, locale: server_service.locale)
        end

        def display_name(member)
          server_service.display_name(user_id: member.id)
        end

        def warnings
          @warnings ||= warnings_repository.all(user_id: event.options['user'])
        end

        def warnings_repository
          @warnings_repository ||= Repositories::WarningsRepository.new(server_service:)
        end
      end
    end
  end
end
