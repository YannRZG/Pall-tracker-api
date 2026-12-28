class CompanyDirectory < ApplicationRecord
  belongs_to :company

  # Chaque directory contient plusieurs entries vers d'autres companies
  has_many :directory_entries, dependent: :destroy
  has_many :target_companies, through: :directory_entries, source: :target_company
end
