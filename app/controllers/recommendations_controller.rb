require "net/http"
require "json"

class RecommendationsController < ApplicationController
  def index
    movie_titles = Movie.joins(:bookmarks).distinct.pluck(:title)

    if movie_titles.empty?
      @recommendations = []
      return
    end

    raw = openai_recommend(movie_titles)
    if raw.nil?
      @recommendations = []
      @error = "Could not get recommendations. Check your OpenAI API key."
      return
    end

    parsed = JSON.parse(raw)
    @recommendations = parsed.map do |rec|
      poster = fetch_poster(rec["title"])
      rec.merge("poster_url" => poster)
    end
  rescue JSON::ParserError
    @recommendations = []
    @error = "Failed to parse AI response."
  end

  private

  def openai_recommend(titles)
    uri = URI("https://api.openai.com/v1/chat/completions")
    http = Net::HTTP.new(uri.host, uri.port)
    http.use_ssl = true
    http.read_timeout = 45

    prompt = <<~PROMPT
      Based on these movies the user loves: #{titles.join(', ')}.
      Recommend 6 other movies they would enjoy.
      For each movie return a JSON array with: title, reason (1 sentence why they'd like it), genre.
      Return ONLY a valid JSON array, no extra text, no markdown.
    PROMPT

    request = Net::HTTP::Post.new(uri)
    request["Authorization"] = "Bearer #{ENV['OPENAI_API_KEY']}"
    request["Content-Type"] = "application/json"
    request.body = {
      model: "gpt-4o-mini",
      max_tokens: 600,
      messages: [{ role: "user", content: prompt }]
    }.to_json

    response = http.request(request)
    data = JSON.parse(response.body)

    if data["error"]
      Rails.logger.error("OpenAI error: #{data['error']}")
      return nil
    end

    data.dig("choices", 0, "message", "content")&.strip
  rescue StandardError => e
    Rails.logger.error("Recommendations OpenAI error: #{e.message}")
    nil
  end

  def fetch_poster(title)
    uri = URI("https://tmdb.lewagon.com/search/movie")
    uri.query = URI.encode_www_form(query: title)
    response = Net::HTTP.get_response(uri)
    data = JSON.parse(response.body)
    first = data["results"]&.find { |r| r["poster_path"].present? }
    first ? "https://image.tmdb.org/t/p/w500#{first['poster_path']}" : nil
  rescue StandardError
    nil
  end
end
