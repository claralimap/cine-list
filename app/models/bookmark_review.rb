class BookmarkReview < ApplicationRecord
  belongs_to :bookmark

  validates :content, presence: true, length: { minimum: 10 }
  validates :rating, presence: true, inclusion: { in: 1..5 }
  validates :bookmark_id, uniqueness: true
end
