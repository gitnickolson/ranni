# frozen_string_literal: true

Sequel.migration do
  change do
    create_table(:warnings) do
      primary_key :id
      String :server_id, null: false
      String :user_id, null: false
      String :moderator_id, null: false
      String :reason, null: false, size: 200
      Date :date, null: false, default: Sequel::CURRENT_TIMESTAMP

      index %i[server_id user_id]
    end
  end
end
