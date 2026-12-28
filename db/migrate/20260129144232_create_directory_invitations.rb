class CreateDirectoryInvitations < ActiveRecord::Migration[8.0]
  def change
    create_table :directory_invitations do |t|
      t.string :email
      t.references :company, null: false, foreign_key: true
      t.references :role, null: false, foreign_key: true
      t.integer :status
      t.string :token

      t.timestamps
    end
  end
end
