class Role < ApplicationRecord
  has_many :user_connections
  has_many :companies
  has_many :signup_requests

  validates :name, :code, presence: true
  validates :code, uniqueness: true
end
