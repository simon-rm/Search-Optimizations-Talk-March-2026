class Place < ApplicationRecord
  # LOCATION SEARCH

  scope :old_with_distance_to, ->(lat, lng) do
    lat, lng = Float(lat), Float(lng) rescue return none

    select("*, calculate_distance(lat, lng, #{lat}, #{lng}) AS distance")
  end

  scope :old_order_by_closeness_to, ->(lat, lng) do
    old_with_distance_to(lat, lng).order(:distance)
  end

  # scope :with_distance_to, ->(lat, lng) do
  #  lat, lng = Float(lat), Float(lng) rescue return none
  #
  #  select <<~SQL 
  #    *, ST_Distance(ST_Point(lng, lat, 4326)::geography, 
  #                   ST_Point(#{lng}, #{lat}, 4326)::geography) AS distance
  #  SQL
  # end

  scope :order_by_closeness_to, ->(lat, lng) do
    lat, lng = Float(lat), Float(lng) rescue return none

    order(Arel.sql(<<~SQL)) 
      ST_Point(lng, lat, 4326)::geography <-> ST_Point(#{lng}, #{lat}, 4326)::geography
    SQL
  end

  # TEXT SEARCH
  scope :old_text_search, ->(text) do
    scope = all
    text.split.each do |word|
      scope = scope.where("name ILIKE ?", "%#{word}%")
    end
    scope
  end

  scope :text_search, ->(text) do
    search_expression = text.split.map { |word| "#{word}:*" }.join(" & ")
    where("to_tsvector('simple', name) @@ to_tsquery('simple', ?)", search_expression)
  end

  # COMBINED SEARCH

  scope :search, ->(text, lat, lng) do
    text_matches_threshold = 5000

    low_number_of_matches = text_search(text).limit(text_matches_threshold).count < text_matches_threshold

    if low_number_of_matches
      where(id: text_search(text).limit(text_matches_threshold)).order_by_closeness_to(lat, lng)
    else
      text_search(text).order_by_closeness_to(lat, lng)
    end
  end
end
