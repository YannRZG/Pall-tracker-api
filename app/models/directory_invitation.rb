class DirectoryInvitation < ApplicationRecord
  belongs_to :company          # company qui invite
  belongs_to :role
  belongs_to :creator, class_name: "User", optional: true

  enum :status, { pending: 0, accepted: 1, rejected: 2 }

  validates :email, presence: true
end
