class CreatePaletteRecordValidations < ActiveRecord::Migration[8.0]
  def change
    create_table :palette_record_validations do |t|
      t.references :palette_record, null: false, foreign_key: true
      t.references :company, null: false, foreign_key: true
      t.references :role
      t.references :user, null: false, foreign_key: true
      t.datetime :validated_at, null: true

      t.timestamps
    end
  end
end
