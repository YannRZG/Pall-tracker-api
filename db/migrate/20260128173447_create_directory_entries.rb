class CreateDirectoryEntries < ActiveRecord::Migration[8.0]
  def change
    create_table :directory_entries do |t|
      t.references :company_directory, null: false, foreign_key: true
      t.references :target_company, null: false, foreign_key: { to_table: :companies }
      t.references :role, null: false, foreign_key: true
      t.timestamps
    end

    add_index :directory_entries, [ :company_directory_id, :target_company_id ], unique: true, name: "index_directory_entries_unique"
  end
end
