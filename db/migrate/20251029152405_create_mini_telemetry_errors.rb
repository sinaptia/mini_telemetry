class CreateMiniTelemetryErrors < ActiveRecord::Migration[8.1]
  def change
    create_table :mini_telemetry_errors do |t|
      t.text :backtrace, null: false
      t.string :error_class, null: false
      t.string :fingerprint, null: false
      t.string :message, null: false
      t.datetime :resolved_at
      t.string :severity, null: false
      t.string :source, null: false

      t.timestamps
    end
    add_index :mini_telemetry_errors, :fingerprint, unique: true
  end
end
