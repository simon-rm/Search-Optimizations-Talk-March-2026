class AddGinIndexToNameOnPlaces < ActiveRecord::Migration[8.1]
  def change
    add_index :places, "to_tsvector('simple', name)", using: :gin
  end
end
