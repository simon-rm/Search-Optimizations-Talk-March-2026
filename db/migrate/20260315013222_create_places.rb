class CreatePlaces < ActiveRecord::Migration[8.1]
  def change
    create_table :places do |t|
      t.string :name
      t.float :lat
      t.float :lng

      t.timestamps
    end
  end
end
