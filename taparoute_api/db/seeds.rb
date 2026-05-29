# db/seeds.rb
Bar.destroy_all 
Route.destroy_all
Bar.destroy_all

Bar.create!(
  nombre: "Los Diamantes",
  tapa_actual: "Pescaito Frito",
  latitud: 37.17393,
  longitud: -3.59942,
  valoracion: 5,
  precio_medio: 3.5 # Precio predeterminado por consumición + tapa
)

Bar.create!(
  nombre: "Bodegas Castañeda",
  tapa_actual: "Tabla de quesos y jamón",
  latitud: 37.17649,
  longitud: -3.59681,
  valoracion: 5,
  precio_medio: 4.0
)

Bar.create!(
  nombre: "La Bella y la Bestia II",
  tapa_actual: "Rosada con patatas y hamburguesita",
  latitud: 37.17691,
  longitud: -3.59795,
  valoracion: 4,
  precio_medio: 3.8
)

Bar.create!(
  nombre: "La Antigualla",
  tapa_actual: "Rosca gigante de lomo y queso",
  latitud: 37.17842,
  longitud: -3.59851,
  valoracion: 3,
  precio_medio: 3.0
)

Bar.create!(
  nombre: "Los Manueles",
  tapa_actual: "Croquetón de la casa",
  latitud: 37.17551,
  longitud: -3.59772,
  valoracion: 4,
  precio_medio: 4.2
)

Bar.create!(
  nombre: "Taberna El Avila",
  tapa_actual: "Minititilla (Jamón asado)",
  latitud: 37.17185,
  longitud: -3.59914,
  valoracion: 5,
  precio_medio: 3.7
)

Bar.create!(
  nombre: "Bar Niza",
  tapa_actual: "Patatas bravas caseras",
  latitud: 37.18120,
  longitud: -3.60250,
  valoracion: 4,
  precio_medio: 3.2
)

puts "Base de datos rellenada con los bares de prueba"
