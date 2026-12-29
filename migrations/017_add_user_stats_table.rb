# frozen_string_literal: true

Sequel.migration do
  change do
    create_table(:user_statistics) do
      primary_key :id
      String :server_id, null: false
      String :user_id, null: false
      Date :date, null: false, default: Sequel::CURRENT_TIMESTAMP
      Integer :message_count, null: false, default: 0
      Integer :voice_time, null: false, default: 0
      Integer :xp_gained, null: false, default: 0
      Integer :text_xp_gained, null: false, default: 0
      Integer :voice_xp_gained, null: false, default: 0
    end

    alter_table(:user_statistics) do
      add_index %i[server_id user_id date], name: :unique_user_id_and_day_per_server, unique: true
    end
  end
end
