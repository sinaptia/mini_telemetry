class CreateMiniTelemetryEvents < ActiveRecord::Migration[8.1]
  def change
    create_table :mini_telemetry_events do |t|
      t.integer :allocations, null: false
      t.float :cpu_time, null: false
      t.float :duration, null: false
      t.float :end, null: false
      t.boolean :errored, null: false, default: false
      t.float :gc_time, null: false
      t.references :identifier, null: false, foreign_key: { to_table: :mini_telemetry_identifiers }
      t.float :idle_time, null: false
      t.json :payload
      t.float :time, null: false
      t.string :transaction_id, null: false

      t.timestamps
    end

    add_index :mini_telemetry_events, :errored
    add_index :mini_telemetry_events, [ :identifier_id, :created_at ]
    add_index :mini_telemetry_events, [ :identifier_id, :duration ]
  end
end
