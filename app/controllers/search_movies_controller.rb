require "open-uri"
require "json"

class SearchMoviesController < ApplicationController
  def index
    query = params[:query].to_s.strip
    return render json: [] if query.blank? || query.length < 3

    encoded_query = URI.encode_www_form_component(query)

    movie_results = fetch_tmdb("search/movie", encoded_query)
    tv_results    = fetch_tmdb("search/tv", encoded_query)

    all_results = []

    movie_results.first(4).each do |r|
      next if r["poster_path"].blank?
      movie = Movie.find_or_create_by(title: r["title"].to_s.strip) do |m|
        m.overview   = r["overview"].presence || "No overview available."
        m.poster_url = "https://image.tmdb.org/t/p/w500#{r['poster_path']}"
        m.rating     = r["vote_average"] || 0
      end
      all_results << {
        id:         movie.id,
        title:      movie.title,
        year:       r["release_date"]&.first(4),
        poster_url: "https://image.tmdb.org/t/p/w92#{r['poster_path']}",
        type:       "Movie"
      }
    end

    tv_results.first(4).each do |r|
      next if r["poster_path"].blank?
      title = (r["name"] || r["original_name"]).to_s.strip
      movie = Movie.find_or_create_by(title: title) do |m|
        m.overview   = r["overview"].presence || "No overview available."
        m.poster_url = "https://image.tmdb.org/t/p/w500#{r['poster_path']}"
        m.rating     = r["vote_average"] || 0
      end
      all_results << {
        id:         movie.id,
        title:      title,
        year:       r["first_air_date"]&.first(4),
        poster_url: "https://image.tmdb.org/t/p/w92#{r['poster_path']}",
        type:       "TV Show"
      }
    end

    render json: all_results
  rescue StandardError => e
    Rails.logger.error("SearchMovies error: #{e.message}")
    render json: []
  end

  private

  def fetch_tmdb(path, encoded_query)
    response = URI.open("https://tmdb.lewagon.com/#{path}?query=#{encoded_query}")
    JSON.parse(response.read)["results"] || []
  rescue StandardError
    []
  end
end
