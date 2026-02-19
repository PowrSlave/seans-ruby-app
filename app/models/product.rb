# frozen_string_literal: true

# Product model for SnowCapCo winter beanie e-commerce store
# Demonstrates Active Record pluck usage patterns for SAST testing
class Product < ActiveRecord::Base
  establish_connection :primary
  
  validates :name, presence: true, length: { minimum: 3, maximum: 100 }
  validates :description, presence: true, length: { minimum: 10, maximum: 500 }
  validates :price, presence: true, numericality: { greater_than: 0 }
  validates :color, presence: true, length: { minimum: 2, maximum: 30 }
  validates :material, presence: true, length: { minimum: 2, maximum: 50 }
  validates :in_stock, inclusion: { in: [true, false] }

  # Scope for available products
  scope :available, -> { where(in_stock: true) }
  scope :by_material, ->(material) { where(material: material) if material.present? }
  scope :by_color, ->(color) { where(color: color) if color.present? }

  # Method to format price for display
  def formatted_price
    "$#{price.to_f}"
  end

  # Method to check if product is affordable (under $30)
  def affordable?
    price < 30.0
  end
end