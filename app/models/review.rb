class Review < ApplicationRecord
  belongs_to :list

  validates :movie_name, presence: true
  validates :comment, presence: true, length: { minimum: 10 }
  validates :rating, presence: true, inclusion: { in: 1..5 }
end
