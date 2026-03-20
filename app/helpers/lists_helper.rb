module ListsHelper
  def list_cover_url(list)
    if list.cover_image.attached?
      url_for(list.cover_image)
    elsif list.image_url.present?
      list.image_url
    else
      image_path("cinema.jpg")
    end
  end
end
