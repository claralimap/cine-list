require "net/http"
require "json"

class SummarizeReviewsController < ApplicationController
  def create
    list = List.find(params[:list_id])
    reviews = list.reviews.order(created_at: :desc)

    return render json: { error: "Not enough reviews to summarize" }, status: :unprocessable_entity if reviews.size < 2

    summary = openai_summarize(reviews)
    return render json: { error: "Failed to generate summary" }, status: :service_unavailable if summary.nil?

    render json: { summary: summary }
  end

  private

  def openai_summarize(reviews)
    reviews_text = reviews.map { |r| "Rating: #{r.rating}/5 — #{r.content}" }.join("\n")

    uri = URI("https://api.openai.com/v1/chat/completions")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.read_timeout = 30

    request = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Bearer #{ENV['OPENAI_API_KEY']}"
    request["Content-Type"] = "application/json"
    request.body = {
      model: "gpt-4o-mini",
      max_tokens: 150,
      messages: [{
        role: "user",
        content: "Summarize these movie list reviews in 2-3 sentences. Give an overall vibe and suggest if it's worth watching.\n\nReviews:\n#{reviews_text}"
      }]
    }.to_json

    response = http.request(request)
    data = JSON.parse(response.body)

    if data["error"]
      Rails.logger.error("OpenAI error: #{data['error']}")
      return nil
    end

    data.dig("choices", 0, "message", "content")&.strip
  rescue StandardError => e
    Rails.logger.error("SummarizeReviews error: #{e.message}")
    nil
  end
end
