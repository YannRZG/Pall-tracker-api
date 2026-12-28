class PaletteRecordValidation < ApplicationRecord
  belongs_to :palette_record
  belongs_to :company
  belongs_to :user
  belongs_to :role

  validates :role_id, presence: true
  validates :company_id, uniqueness: { scope: [ :palette_record_id, :role ] }
end
