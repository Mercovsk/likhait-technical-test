class Category < ApplicationRecord
  has_many :expenses, dependent: :destroy

  validates :name, presence: true
  validates :name, uniqueness: true
  validates :name, length: { maximum: 100 }
end
