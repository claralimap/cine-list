class CreateBookmarkReviews < ActiveRecord::Migration[8.1]
  def change
    create_table :bookmark_reviews do |t|
      t.text :content
      t.integer :rating
      t.references :bookmark, null: false, foreign_key: true

      t.timestamps
    end
  end
end
