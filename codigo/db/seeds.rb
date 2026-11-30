# frozen_string_literal: true

# Admin por defecto
User.find_or_create_by!(email: "admin@megabike.com") do |u|
  u.name = "Admin Mega Bike"
  u.password = "admin12345"
  u.password_confirmation = "admin12345"
  u.role = :admin
  u.confirmed_at = Time.current
end

User.find_or_create_by!(email: "cliente@megabike.com") do |u|
  u.name = "Cliente de prueba"
  u.password = "cliente12345"
  u.password_confirmation = "cliente12345"
  u.role = :customer
  u.confirmed_at = Time.current
end

# Las cuentas de prueba quedan confirmadas aunque ya existieran sin confirmar
User.where(email: ["admin@megabike.com", "cliente@megabike.com"], confirmed_at: nil).update_all(confirmed_at: Time.current)

# Limpieza de duplicados del catálogo anterior (nombres viejos sin marca/categoría,
# reemplazados por versiones más específicas en la lista de abajo).
Product.where(brand_id: nil, name: ["Bicicleta urbana", "Mountain bike"]).destroy_all

# Catálogo de ejemplo (bicicletas, repuestos y accesorios)
samples = [
  { name: "Bicicleta urbana Aro 28", description: "Ideal para ciudad y trayectos cortos.", price: 780000, stock: 5, active: true, brand: "Venzo", category: "bicicleta" },
  { name: "Mountain bike Aro 29", description: "Para senderos y terrenos irregulares, cambios Shimano.", price: 950000, stock: 3, active: true, brand: "Raleigh", category: "bicicleta" },
  { name: "Bicicleta plegable", description: "Compacta, ideal para guardar en espacios chicos.", price: 690000, stock: 2, active: true, brand: "Venzo", category: "bicicleta" },
  { name: "Cubierta 26x1.95", description: "Cubierta reforzada anti-pinchazos.", price: 45000, stock: 18, active: true, brand: "Kenda", category: "repuesto" },
  { name: "Cadena 9v", description: "Cadena reforzada compatible con la mayoría de los cambios.", price: 35000, stock: 25, active: true, brand: "Shimano", category: "repuesto" },
  { name: "Kit de frenos a disco", description: "Pastillas y disco delantero/trasero.", price: 75000, stock: 10, active: true, brand: "Shimano", category: "repuesto" },
  { name: "Cámara 26\"", description: "Cámara de repuesto válvula Schrader.", price: 12000, stock: 40, active: true, brand: "Kenda", category: "repuesto" },
  { name: "Casco", description: "Protección esencial para andar seguro.", price: 110000, stock: 15, active: true, brand: "Bell", category: "accesorio" },
  { name: "Luces LED", description: "Juego de luces delantera y trasera.", price: 32000, stock: 20, active: true, brand: "Genérico", category: "accesorio" },
  { name: "Portabidón", description: "Soporte de aluminio para cuadro.", price: 15000, stock: 30, active: true, brand: "Genérico", category: "accesorio" },
  { name: "Guantes de ciclismo", description: "Guantes acolchados, talles S a XL.", price: 26000, stock: 22, active: true, brand: "Genérico", category: "accesorio" }
]

samples.each do |attrs|
  brand = Brand.find_or_create_by!(name: attrs[:brand])
  category = Category.find_or_create_by!(name: attrs[:category])
  product = Product.find_or_initialize_by(name: attrs[:name])
  product.assign_attributes(attrs.except(:brand, :category).merge(brand_id: brand.id, category_id: category.id))
  product.save!
end
