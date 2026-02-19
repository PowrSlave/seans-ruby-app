# frozen_string_literal: true

class API::V3::SelectListProductsController < API::V3::ProductsController

  def index
    authorize Product

    products = Product.available

    # Apply select list specific filters
    products = products.by_material(params[:material]) if params[:material].present?
    products = products.by_color(params[:color]) if params[:color].present?
    products = products.where('name ILIKE ?', "%#{params[:name_i_cont]}%") if params[:name_i_cont].present?
    products = products.where(price: params[:min_price]..params[:max_price]) if params[:min_price].present? && params[:max_price].present?

    # Select list specific ordering - by name for easy selection
    products = products.order(:name)

    if params[:page].present?
      @pagy, records = paginate(products, vars: { limit: params[:limit] })

      render json: records,
        each_serializer: ::V3::ProductSerializer,
        fields: select_list_allowed_attributes,
        scope: current_api_user,
        meta: pagy_metadata(@pagy)
    else
      render json: products,
        each_serializer: ::V3::ProductSerializer,
        fields: select_list_allowed_attributes,
        scope: current_api_user
    end
  end

  def stats
    authorize Product

    stats = {
      total_selectable_products: Product.available.count,
      materials: Product.available.distinct.pluck(:material).compact,
      colors: Product.available.distinct.pluck(:color).compact,
      price_ranges: {
        budget: Product.available.where('price < ?', 20).count,
        mid_range: Product.available.where('price >= ? AND price < ?', 20, 50).count,
        premium: Product.available.where('price >= ?', 50).count
      }
    }

    render json: stats
  end

  def show
    product = Product.where(name: params[:name]).available.
      includes(:user). # Include user association if needed for select list context
      limit(1).first

    return respond_with_not_found_error('Product') unless product

    authorize product

    render json: product,
      serializer: ::V3::SelectListProductSerializer,
      scope: current_api_user
  end

  private

  def select_list_allowed_attributes
    # For select lists, we only need basic identifying information
    [:id, :name, :price, :color, :material, :in_stock]
  end
end