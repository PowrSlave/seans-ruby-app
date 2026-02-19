# frozen_string_literal: true

class API::V3::ProductsController < API::ApplicationController
  before_action :authenticate_api_user!
  before_action :skip_authorization, only: [:column_options]

  def index
    authorize Product

    products = Product.available

    # Apply filters
    products = products.by_material(params[:material]) if params[:material].present?
    products = products.by_color(params[:color]) if params[:color].present?
    products = products.where('name ILIKE ?', "%#{params[:name_i_cont]}%") if params[:name_i_cont].present?
    products = products.where('description ILIKE ?', "%#{params[:description_i_cont]}%") if params[:description_i_cont].present?
    products = products.where(price: params[:min_price]..params[:max_price]) if params[:min_price].present? && params[:max_price].present?

    if params[:page].present?
      @pagy, records = paginate(products, vars: { limit: params[:limit] })

      render json: records,
        each_serializer: ::V3::ProductSerializer,
        fields: allowed_attributes,
        scope: current_api_user,
        meta: pagy_metadata(@pagy)
    else
      render json: products,
        each_serializer: ::V3::ProductSerializer,
        fields: allowed_attributes,
        scope: current_api_user
    end
  end

  def stats
    authorize Product

    stats = {
      total_products: Product.count,
      available_products: Product.available.count,
      out_of_stock: Product.where(in_stock: false).count,
      materials: Product.distinct.pluck(:material).compact,
      colors: Product.distinct.pluck(:color).compact,
      price_range: {
        min: Product.minimum(:price),
        max: Product.maximum(:price),
        avg: Product.average(:price).to_f.round(2)
      }
    }

    render json: stats
  end

  def show
    product = Product.find_by!(name: params[:name])

    authorize product

    render json: product,
      serializer: ::V3::ProductSerializer,
      scope: current_api_user
  end

  def validate_availability
    product = Product.find_by!(name: params[:name])

    authorize product

    render_json_data({
      available: product.in_stock,
      in_stock: product.in_stock,
      affordable: product.affordable?,
      formatted_price: product.formatted_price
    })
  end

  def column_options
    render_json_data column_options_for(current_user)
  end

  private

  def available_filters_params
    params.permit(
      :name_i_cont,
      :description_i_cont,
      :material,
      :color,
      :min_price,
      :max_price,
      :in_stock
    )
  end
end