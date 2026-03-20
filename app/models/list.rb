class List < ApplicationRecord
  has_many :bookmarks, dependent: :destroy
  has_many :movies, through: :bookmarks
  has_one_attached :cover_image
  has_many :reviews, dependent: :destroy

  validates :name, presence: true, uniqueness: true
end
