module QueryCounter
  def count_queries
    count = 0

    callback = lambda do |_name, _start, _finish, _message_id, values|
      sql = values[:sql].to_s
      return if sql.match?(/\A(?:BEGIN|COMMIT|ROLLBACK|SAVEPOINT|RELEASE)/)
      return if sql.include?("pg_tables") || sql.include?("SCHEMA")

      count += 1
    end

    ActiveSupport::Notifications.subscribed(callback, "sql.active_record") do
      yield
    end

    count
  end
end

RSpec.configure do |config|
  config.include QueryCounter
end
