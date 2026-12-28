class CreatePaletteRecords < ActiveRecord::Migration[8.0]
  def change
    create_table :palette_records do |t|
      t.references :user, null: false
      t.references :shipper, null: false
      t.references :carrier, null: false
      t.references :recipient, null: false
      t.bigint :shipper_entry_id
      t.bigint :carrier_entry_id
      t.bigint :recipient_entry_id
      t.references :company
      t.integer :week
      t.datetime :date
      t.string :transport
      t.string :loading_point
      t.string :delivery_point
      t.integer :loaded
      t.integer :rendered
      t.integer :delivered
      t.integer :returned
      t.string :comment

      t.timestamps
    end
  end
end
