class AddCreatorCompanyToPaletteRecords < ActiveRecord::Migration[8.0]
  def change
    add_reference :palette_records, :creator_company, foreign_key: { to_table: :companies }, null: false
  end
end
