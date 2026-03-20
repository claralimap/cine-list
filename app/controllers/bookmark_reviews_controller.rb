class BookmarkReviewsController < ApplicationController
  def new
    @bookmark = Bookmark.find(params[:bookmark_id])
    @bookmark_review = BookmarkReview.new
  end

  def create
    @bookmark = Bookmark.find(params[:bookmark_id])
    @bookmark_review = BookmarkReview.new(bookmark_review_params)
    @bookmark_review.bookmark = @bookmark

    if @bookmark_review.save
      redirect_to list_path(@bookmark.list), notice: "Review added!"
    else
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    @bookmark_review = BookmarkReview.find(params[:id])
    @bookmark = @bookmark_review.bookmark
    @bookmark_review.destroy
    redirect_to list_path(@bookmark.list), status: :see_other
  end

  private

  def bookmark_review_params
    params.require(:bookmark_review).permit(:content, :rating)
  end
end
