class CreateMiniTelemetryEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :mini_telemetry_events do |t|
      t.integer :allocations
      t.float :cpu_time
      t.float :duration
      t.float :end
      t.float :gc_time
      t.references :identifier, null: false, foreign_key: { to_table: :mini_telemetry_identifiers }
      t.float :idle_time
      t.json :payload
      t.float :time
      t.string :transaction_id

      t.timestamps
    end
  end
end
