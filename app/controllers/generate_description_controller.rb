require "net/http"
require "json"

class GenerateDescriptionController < ApplicationController
  def create
    name = params[:name].to_s.strip
    return render json: { error: "List name required" }, status: :bad_request if name.blank?

    description = openai_generate(name)
    return render json: { error: "Failed to generate description" }, status: :service_unavailable if description.nil?

    render json: { description: description }
  end

  private

  def openai_generate(name)
    uri = URI("https://api.openai.com/v1/chat/completions")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.read_timeout = 30

    request = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Bearer #{ENV['OPENAI_API_KEY']}"
    request["Content-Type"] = "application/json"
    request.body = {
      model: "gpt-4o-mini",
      max_tokens: 100,
      messages: [{
        role: "user",
        content: "Generate a short, engaging 2-sentence description for a movie watchlist called '#{name}'. Be creative and cinematic."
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
    Rails.logger.error("GenerateDescription error: #{e.message}")
    nil
  end
end
