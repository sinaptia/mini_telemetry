class CreateMiniTelemetryIdentifiers < ActiveRecord::Migration[8.1]
  def change
    create_table :mini_telemetry_identifiers do |t|
      t.string :name, null: false
      t.string :event_name, null: false

      t.timestamps
    end
    add_index :mini_telemetry_identifiers, :name, unique: true
  end
end
