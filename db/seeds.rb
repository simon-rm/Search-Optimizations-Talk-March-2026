Place.delete_all
total = 1_000_000
batch = []

total.times do |i|
  batch << {
    name: "#{Faker::Address.city}-#{i}",
    lat: rand(-90.0..90.0),
    lng: rand(-180.0..180.0)
  }

  if batch.size >= 1000
    Place.insert_all(batch)
    batch = []
  end
end
