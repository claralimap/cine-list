class Bookmark < ApplicationRecord
  belongs_to :movie
  belongs_to :list
  has_one :bookmark_review, dependent: :destroy

  validates :comment, presence: true, length: { minimum: 6 }
  validates :movie_id, uniqueness: { scope: :list_id }
end
