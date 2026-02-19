# frozen_string_literal: true

class API::V3::FilterOptions::Products::ClothingReportingsController < API::V3::FilterOptions::BaseController
  def index
    base_query = policy_scope(Product)
    query = Finder.new(base_query: base_query, default_sorting_column: 'textile_composition', default_sorting_order: 'asc')
    query.add_filters(available_filters_params)
    products = query.execute
    clothing_reportings = products.pluck(:textile_composition).compact.uniq

    render_json_data(clothing_reportings)
  end

  private

  def available_filters_params
    params.permit(:textile_composition_i_cont)
  end
end