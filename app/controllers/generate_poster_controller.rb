require "net/http"
require "json"

class GeneratePosterController < ApplicationController
  def create
    description = params[:description].to_s.strip
    return render json: { error: "Description required" }, status: :bad_request if description.blank?

    result = dalle_generate(description)

    if result[:error]
      render json: { error: result[:error] }, status: :unprocessable_entity
    else
      render json: { image_url: result[:image_url] }
    end
  end

  private

  def dalle_generate(description)
    uri = URI("https://api.openai.com/v1/images/generations")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.read_timeout = 90
    http.open_timeout = 10

    request = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Bearer #{ENV['OPENAI_API_KEY']}"
    request["Content-Type"] = "application/json"
    request.body = {
      model: "dall-e-3",
      prompt: description,
      n: 1,
      size: "1024x1024"
    }.to_json

    response = http.request(request)
    data = JSON.parse(response.body)

    if data["error"]
      { error: data.dig("error", "message") || "OpenAI API error" }
    elsif data.dig("data", 0, "url")
      { image_url: data.dig("data", 0, "url") }
    else
      { error: "Unexpected response from OpenAI" }
    end
  rescue Net::ReadTimeout
    { error: "Request timed out — DALL-E can take up to 60 seconds. Please try again." }
  rescue StandardError => e
    { error: e.message }
  end
end
