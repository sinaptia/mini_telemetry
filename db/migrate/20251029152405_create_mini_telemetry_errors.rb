class CreateMiniTelemetryErrors < ActiveRecord::Migration[8.1]
  def change
    create_table :mini_telemetry_errors do |t|
      t.string :error_class
      t.string :fingerprint, null: false
      t.string :message
      t.datetime :resolved_at
      t.string :severity
      t.string :source

      t.timestamps
    end
  end
end
