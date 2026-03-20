class AddMovieNameAndRenameContentToReviews < ActiveRecord::Migration[8.1]
  def change
    rename_column :reviews, :content, :comment
    add_column :reviews, :movie_name, :string
  end
end
