class PaletteRecord < ApplicationRecord
  # ----------------------
  # Associations
  # ----------------------
  belongs_to :user
  belongs_to :creator_company, class_name: "Company"

  # Associations vers DirectoryEntry
  belongs_to :shipper_entry, class_name: "DirectoryEntry", optional: true
  belongs_to :carrier_entry, class_name: "DirectoryEntry", optional: true
  belongs_to :recipient_entry, class_name: "DirectoryEntry", optional: true

  # Accès direct aux Company via DirectoryEntry
  has_one :shipper, through: :shipper_entry, source: :target_company
  has_one :carrier, through: :carrier_entry, source: :target_company
  has_one :recipient, through: :recipient_entry, source: :target_company

  has_many :palette_record_validations, dependent: :destroy

  # ----------------------
  # Enum et validations
  # ----------------------
  attribute :status, :string, default: "draft"
  enum :status, { draft: "draft", pending: "pending", delivered: "delivered", closed: "closed", locked: "locked" }

  validates :shipper_entry, :carrier_entry, :recipient_entry, presence: true
  validate :actors_in_directory
  validate :companies_only

  before_update :prevent_update_if_locked

  after_create  { NotifyDirectoryService.new(self).call }
  after_update  { NotifyDirectoryService.new(self).call }

  # ----------------------
  # Permissions édition
  # ----------------------
  def editable_by?(user)
    return false unless user
    case status
    when "draft"
      true
    when "pending"
      !delivery_fields_present?
    when "delivered", "closed", "locked"
      false
    end
  end

  def delivery_fields_present?
    delivered.present? || returned.present?
  end

  # ----------------------
  # Validation / verrouillage
  # ----------------------
  def all_roles_validated?
    [ shipper, carrier, recipient ].compact.all? do |company|
      palette_record_validations.where(company: company).where.not(validated_at: nil).exists?
    end
  end

  def lock_if_fully_validated!
    return unless all_roles_validated?
    update(status: "locked")
  end

  def locked?
    status == "locked"
  end

  def prevent_update_if_locked
    return unless locked?
    errors.add(:base, "Record verrouillé")
    throw(:abort)
  end

  # ----------------------
  # Dettes
  # ----------------------
  def loading_debt
    loaded.to_i - rendered.to_i
  end

  def delivery_debt
    delivered.to_i - returned.to_i
  end

  # ----------------------
  # Validations custom
  # ----------------------
  private

  # Vérifie que les acteurs sont bien dans le répertoire de l’entreprise créatrice
  def actors_in_directory
    directory = creator_company.company_directory
    [ shipper&.id, carrier&.id, recipient&.id ].compact.each do |company_id|
      unless directory.target_companies.pluck(:id).include?(company_id)
        errors.add(:base, "Un acteur n'est pas dans le répertoire de #{creator_company.name}")
      end
    end
  end

  # Vérifie que les entrées sont des companies existantes
  def companies_only
    errors.add(:shipper_entry_id, "invalide") unless Company.exists?(shipper&.id)
    errors.add(:carrier_entry_id, "invalide") unless Company.exists?(carrier&.id)
    errors.add(:recipient_entry_id, "invalide") unless Company.exists?(recipient&.id)
  end

  # ----------------------
  # Scopes par rôle
  # ----------------------
  scope :for_shipper, ->(user) { joins(:shipper_entry).where(directory_entries: { target_company_id: user.company_id }) }
  scope :for_carrier, ->(user) { joins(:carrier_entry).where(directory_entries: { target_company_id: user.company_id }) }
  scope :for_recipient, ->(user) { joins(:recipient_entry).where(directory_entries: { target_company_id: user.company_id }) }
end
