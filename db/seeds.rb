# frozen_string_literal: true

# Seeds for SnowCapCo winter beanie e-commerce store
# Creates 10 different winter beanies with realistic data

puts "🧶 Seeding SnowCapCo winter beanies..."

Product.destroy_all

beanies = [
  {
    name: "The Slouchy Wool Classic",
    description: "A relaxed-fit beanie made from 100% merino wool. Perfect for casual winter days with a touch of elegance.",
    price: 28.99,
    color: "Charcoal Gray",
    material: "Merino Wool",
    textile_composition: "100% Merino Wool",
    in_stock: true
  },
  {
    name: "The Pom-Pom Beanie Deluxe",
    description: "Features a fluffy pom-pom on top and ribbed knit design. A playful addition to any winter wardrobe.",
    price: 22.50,
    color: "Forest Green",
    material: "Acrylic Blend",
    textile_composition: "80% Acrylic, 20% Polyester",
    in_stock: true
  },
  {
    name: "Alpine Adventure Thermal",
    description: "Double-layered thermal beanie designed for extreme cold conditions. Perfect for skiing and snowboarding.",
    price: 35.00,
    color: "Navy Blue",
    material: "Thermal Fleece",
    textile_composition: "100% Polyester Fleece",
    in_stock: false
  },
  {
    name: "Urban Street Style",
    description: "Modern cuffed beanie with minimalist design. Ideal for city life and everyday wear.",
    price: 18.99,
    color: "Black",
    material: "Cotton Blend",
    textile_composition: "60% Cotton, 40% Polyester",
    in_stock: true
  },
  {
    name: "Nordic Pattern Wonder",
    description: "Traditional fair-isle pattern with snowflake motifs. Handcrafted with authentic Nordic techniques.",
    price: 42.00,
    color: "Cream White",
    material: "Alpaca Wool",
    textile_composition: "90% Alpaca, 10% Silk",
    in_stock: true
  },
  {
    name: "The Fisherman's Friend",
    description: "Thick cable-knit beanie inspired by maritime tradition. Durable and warm for harsh weather.",
    price: 31.75,
    color: "Ocean Blue",
    material: "Merino Wool",
    in_stock: true
  },
  {
    name: "Eco-Friendly Organic",
    description: "Made from 100% organic bamboo fiber. Sustainable, soft, and naturally antibacterial.",
    price: 26.00,
    color: "Sage Green",
    material: "Bamboo Fiber",
    in_stock: false
  },
  {
    name: "The Neon Statement",
    description: "Bold and bright beanie for those who want to stand out. Reflective threading for safety.",
    price: 19.99,
    color: "Neon Pink",
    material: "Acrylic Blend",
    in_stock: true
  },
  {
    name: "Cashmere Luxury Line",
    description: "Premium cashmere beanie with silk lining. The ultimate in comfort and sophistication.",
    price: 89.99,
    color: "Burgundy",
    material: "Cashmere",
    in_stock: true
  },
  {
    name: "The Multi-Color Marvel",
    description: "Vibrant striped beanie with rainbow colors. Hand-dyed with eco-friendly dyes.",
    price: 24.50,
    color: "Rainbow",
    material: "Cotton Blend",
    in_stock: false
  }
]

created_count = 0
beanies.each_with_index do |beanie_data, index|
  beanie = Product.create!(beanie_data)
  created_count += 1
  puts "✅ Created: #{beanie.name} - #{beanie.formatted_price} (#{beanie.color})"
rescue ActiveRecord::RecordInvalid => e
  puts "❌ Failed to create beanie #{index + 1}: #{e.message}"
end

puts "🎉 Successfully created #{created_count} winter beanies!"
puts "📊 In stock: #{Product.available.count}"
puts "📊 Out of stock: #{Product.where(in_stock: false).count}"
puts "📊 Materials available: #{Product.distinct.pluck(:material).join(', ')}"

# Create users for authentication testing
puts "\n👥 Seeding SnowCapCo users for authentication demo..."

User.destroy_all if User.table_exists?

users_data = [
  {
    first_name: "Admin",
    last_name: "User", 
    email: "admin@snowcapco.com",
    password: "password",
    password_confirmation: "password",
    role: "admin",
    bio: "System administrator for SnowCapCo",
    city: "Seattle",
    country: "USA",
    active: true
  },
  {
    first_name: "John",
    last_name: "Smith",
    email: "john.smith@gmail.com",
    password: "password123",
    password_confirmation: "password123",
    role: "customer",
    bio: "Winter sports enthusiast and beanie collector",
    phone: "+1-555-0101",
    city: "Denver",
    country: "USA",
    active: true
  },
  {
    first_name: "Sarah",
    last_name: "Johnson",
    email: "sarah.johnson@university.edu",
    password: "student123",
    password_confirmation: "student123",
    role: "customer",
    bio: "College student who loves staying warm in style",
    city: "Boston",
    country: "USA",
    active: true
  },
  {
    first_name: "Mike",
    last_name: "Chen",
    email: "mike.chen@techcorp.com",
    password: "corporate456",
    password_confirmation: "corporate456",
    role: "customer",
    bio: "Software engineer with a passion for quality winter gear",
    phone: "+1-555-0102",
    city: "San Francisco",
    country: "USA",
    active: true
  },
  {
    first_name: "Emily",
    last_name: "Davis",
    email: "emily.davis@gov.ca",
    password: "government789",
    password_confirmation: "government789",
    role: "customer",
    bio: "Government worker who appreciates durable outdoor gear",
    city: "Ottawa",
    country: "Canada",
    active: true
  },
  {
    first_name: "Carlos",
    last_name: "Rodriguez",
    email: "carlos@yahoo.com",
    password: "password321",
    password_confirmation: "password321",
    role: "customer",
    bio: "Outdoor adventure guide and winter gear expert",
    phone: "+1-555-0103",
    city: "Aspen",
    country: "USA",
    active: true
  },
  {
    first_name: "Lisa",
    last_name: "Thompson",
    email: "lisa.thompson@hotmail.com",
    password: "hotmail456",
    password_confirmation: "hotmail456",
    role: "customer",
    bio: "Fashion blogger specializing in winter accessories",
    city: "Toronto",
    country: "Canada",
    active: false
  }
]

users_created = 0
users_data.each_with_index do |user_data, index|
  user = User.create!(user_data)
  users_created += 1
  puts "✅ Created user: #{user.full_name} (#{user.email}) - #{user.role}"
rescue ActiveRecord::RecordInvalid => e
  puts "❌ Failed to create user #{index + 1}: #{e.message}"
end

puts "\n🎉 Successfully created #{users_created} users!"
puts "👑 Admin user: admin@snowcapco.com (password: password)"
puts "👤 Test customers: #{User.where(role: 'customer').count}"
puts "📧 Email domains: #{User.pluck(:email).map { |email| email.split('@').last }.uniq.join(', ')}"

# Demonstrate pluck usage in seeds
puts "\n🔍 Pluck Analysis of Seeded Data:"
puts "📦 Product materials: #{Product.distinct.pluck(:material).join(', ')}"
puts "🎨 Product colors: #{Product.distinct.pluck(:color).join(', ')}"
puts "👥 User roles: #{User.pluck(:role).uniq.join(', ')}"
puts "🌍 User countries: #{User.pluck(:country).compact.uniq.join(', ')}"
puts "🏙️  User cities: #{User.pluck(:city).compact.uniq.join(', ')}"

# Domain analysis using pluck
domain_stats = User.pluck(:email).map { |email| email.split('@').last }
                   .each_with_object(Hash.new(0)) { |domain, hash| hash[domain] += 1 }
puts "📊 Email domain distribution:"
domain_stats.each { |domain, count| puts "   @#{domain}: #{count} users" }