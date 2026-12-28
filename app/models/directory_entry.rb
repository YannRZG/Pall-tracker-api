class DirectoryEntry < ApplicationRecord
  belongs_to :company_directory
  belongs_to :target_company, class_name: "Company"
  belongs_to :role

  validates :role_id, presence: true
  validates :target_company_id, uniqueness: { scope: [ :company_directory_id, :role_id ] }
end
