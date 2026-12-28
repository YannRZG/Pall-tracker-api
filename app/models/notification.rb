# app/models/notification.rb
class Notification < ApplicationRecord
  # Chaque notification appartient à une company (le destinataire)
  belongs_to :company

  # Chaque notification est liée à un record de palette
  belongs_to :palette_record

  # Validations
  validates :message, presence: true
  validates :company_id, presence: true
  validates :palette_record_id, presence: true

  # Scope pratique pour récupérer uniquement les notifications non lues
  scope :unread, -> { where(read: false) }

  # Marquer une notification comme lue
  def mark_as_read!
    update(read: true)
  end
end
