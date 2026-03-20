require "net/http"
require "json"

class SearchPosterController < ApplicationController
  def index
    query = params[:query].to_s.strip
    return render json: [], status: :ok if query.blank?

    uri = URI("https://tmdb.lewagon.com/search/movie")
    uri.query = URI.encode_www_form(query: query)

    response = Net::HTTP.get_response(uri)
    data = JSON.parse(response.body)

    results = (data["results"] || [])
      .select { |r| r["poster_path"].present? }
      .first(4)
      .map do |r|
        {
          title: r["title"],
          poster_url: "https://image.tmdb.org/t/p/w500#{r['poster_path']}",
          year: r["release_date"]&.slice(0, 4)
        }
      end

    render json: results
  rescue StandardError => e
    render json: { error: e.message }, status: :service_unavailable
  end
end
