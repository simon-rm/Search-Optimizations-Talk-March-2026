class Place < ApplicationRecord
  # LOCATION SEARCH

  scope :with_distance_to, ->(lat, lng) do
    lat, lng = Float(lat), Float(lng) rescue return none

    select("*, calculate_distance(lat, lng, #{lat}, #{lng}) AS distance")
  end

  scope :order_by_closeness_to, ->(lat, lng) do
    with_distance_to(lat, lng).order(:distance)
  end

  # TEXT SEARCH
  
  scope :text_search, ->(text) do
    scope = all
    text.split.each do |word|
      scope = scope.where("name ILIKE ?", "%#{word}%")
    end
    scope
  end
end
