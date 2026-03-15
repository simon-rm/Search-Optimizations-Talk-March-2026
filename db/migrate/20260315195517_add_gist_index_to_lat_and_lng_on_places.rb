class AddGistIndexToLatAndLngOnPlaces < ActiveRecord::Migration[8.1]
  def change
    add_index :places, "(ST_Point(lng, lat, 4326)::geography)", using: :gist
  end
end
