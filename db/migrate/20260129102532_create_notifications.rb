# db/migrate/xxxx_create_notifications.rb
class CreateNotifications < ActiveRecord::Migration[8.0]
  def change
    create_table :notifications do |t|
      t.references :company, null: false, foreign_key: true
      t.references :palette_record, null: false, foreign_key: true
      t.string :message, null: false
      t.boolean :read, default: false, null: false

      t.timestamps
    end
  end
end
