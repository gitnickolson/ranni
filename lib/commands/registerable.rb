# frozen_string_literal: true

module Commands
  module Registerable
    DISCORD_LOCALES = %w[
      id da de en-GB en-US es-ES es-419 fr hr it lt hu nl no pl pt-BR
      ro fi sv-SE vi tr cs el bg ru uk hi th zh-CN ja zh-TW ko
    ].freeze
    SUPPORTED_LOCALES = %w[en de].freeze
    SUPPORTED_ENGLISH_LOCALE = 'en'

    def register(bot:)
      description_localizations = command_description_localizations
      bot.register_application_command(self::NAME, description_localizations[:'en-US'] || self::DESCRIPTION,
                                       description_localizations:) do |command|
        register_parameters(command)
      end
    end

    def register_parameters(command)
      self::PARAMETERS.each do |parameter|
        options = parameter_options(parameter)
        command.send(parameter[:type], parameter[:name],
                     options.dig(:description_localizations, :'en-US') || parameter[:description],
                     **options)
      end
    end

    def parameter_options(parameter)
      options = {
        required: parameter[:required],
        description_localizations: parameter_description_localizations(parameter)
      }
      options[:choices] = parameter[:choices] if parameter[:type] == :string
      options
    end

    def command_description_localizations
      DISCORD_LOCALES.to_h do |locale|
        [locale,
         Translations::KeyTranslator.translate_command_description(
           command_path: translation_path,
           locale: SUPPORTED_LOCALES.include?(locale) ? locale : SUPPORTED_ENGLISH_LOCALE,
           fallback_description: self::DESCRIPTION
         )]
      end
    end

    def parameter_description_localizations(parameter)
      DISCORD_LOCALES.to_h do |locale|
        [locale,
         Translations::KeyTranslator.translate_parameter_description(
           command_path: translation_path,
           parameter_name: parameter[:name],
           locale: SUPPORTED_LOCALES.include?(locale) ? locale : SUPPORTED_ENGLISH_LOCALE,
           fallback_description: parameter[:description]
         )]
      end
    end

    def listen(bot:)
      bot.application_command(self::NAME) do |event|
        command = new(bot:, event:)
        command.handle_event
      end
    end

    def translation_path
      name.split('::')[1..]
          .map { |part| part.gsub(/([a-z\d])([A-Z])/, '\1_\2').downcase.to_sym }
          .chunk_while { |current_segment, next_segment| current_segment == next_segment }
          .map(&:first)
    end
  end
end
