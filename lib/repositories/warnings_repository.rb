# frozen_string_literal: true

module Repositories
  class WarningsRepository
    ENTITY = Models::Warning

    def initialize(server_service:)
      @server_service = server_service
    end

    def all(user_id: nil)
      ENTITY.where(server_id:, user_id: user_id&.to_s).all
    end

    def create(user_id:, moderator_id:, reason:)
      ENTITY.create(user_id: user_id.to_s, moderator_id: moderator_id.to_s, reason:,
                    date: server_service.now.to_date, server_id:)
    end

    def delete(id:)
      ENTITY.where(id:, server_id:).delete
    end

    private

    attr_reader :server_service

    def server_id
      server_service.server.id.to_s
    end
  end
end
