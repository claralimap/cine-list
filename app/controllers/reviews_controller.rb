class ReviewsController < ApplicationController
  def index
    @reviews = BookmarkReview.includes(bookmark: [:movie, :list]).order(created_at: :desc)
  end

  def create
    @list = List.find(params[:list_id])
    @review = Review.new(review_params)
    @review.list = @list

    if @review.save
      redirect_to list_path(@list)
    else
      @reviews = @list.reviews.order(created_at: :desc)
      render "lists/show", status: :unprocessable_entity
    end
  end

  def destroy
    @review = Review.find(params[:id])
    @list = @review.list
    @review.destroy
    redirect_to list_path(@list), status: :see_other
  end

  private

  def review_params
    params.require(:review).permit(:movie_name, :comment, :rating)
  end
end
