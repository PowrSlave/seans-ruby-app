# frozen_string_literal: true

class API::FilterOptions::BaseController < API::ApplicationController
  before_action :authenticate_api_user!

  DEFAULT_LIMIT = 20
  MAX_ALLOWED_RECORD_LIMIT = 200

  protected

  def get_filter_options(query)
    query.execute.limit(enforce_item_limit(params[:limit] || DEFAULT_LIMIT)).offset(params[:offset] || 0)
  end

  # `vars` always overrides the default options
  def paginate(collection, distinct: false, vars: {})
    begin
      vars[:limit] = enforce_item_limit(params[:limit] || DEFAULT_LIMIT)

      pagination_arguments = { limit: DEFAULT_LIMIT, overflow: :empty_page }.merge(vars)

      pagyy, records = pagy_countless(
        collection,
        **pagination_arguments
      )
    rescue Pagy::VariableError => _e
      return [{}, []]
    end

    records = records.uniq if distinct

    [pagy_metadata(pagyy), records]
  end

  def enforce_item_limit(item_count)
    [item_count.to_i, MAX_ALLOWED_RECORD_LIMIT].min
  end
end