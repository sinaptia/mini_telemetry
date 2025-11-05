class CreateMiniTelemetryOccurrences < ActiveRecord::Migration[8.1]
  def change
    create_table :mini_telemetry_occurrences do |t|
      t.text :backtrace, null: false
      t.json :context
      t.references :error, null: false, foreign_key: { to_table: :mini_telemetry_errors }

      t.timestamps
    end
  end
end
