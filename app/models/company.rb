class Company < ApplicationRecord
  belongs_to :role
  has_many :users, dependent: :destroy
  has_many :invitations
  # Répertoire de la company (qui contient d'autres companies)
  has_one :company_directory, dependent: :destroy
  has_many :directory_invitations, dependent: :destroy

  after_create :create_company_directory

  # Accès aux companies listées dans le répertoire
  # has_many :directory_entries, through: :company_directory, source: :target_company

  # PaletteRecords créés par cette company
  has_many :created_palette_records, class_name: "PaletteRecord", foreign_key: "creator_company_id"

  # PaletteRecordValidations associées
  has_many :palette_record_validations

  scope :approved, -> { where(approved: true) }
  scope :pending, -> { where(approved: false) }

  validates :name, presence: true

  private

  def create_company_directory
    CompanyDirectory.create!(company: self)
  end
end
