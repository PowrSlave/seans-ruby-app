# frozen_string_literal: true

# EXACT copy of flagging example structure - minimal and clean
class API::V2::FilterOptions::ProductsController < API::V2::FilterOptions::BaseController
  def index
    records = fetch_records(base_query, available_filters_params)

    organization_ids = available_filters_params[:organization_id_in].presence ||
      [available_filters_params[:organization_id_eq]].compact

    if other_conditions[:organization_products_not_included]
      records = fetch_records(
        Product.where(organization_id: organization_ids).where.not(id: records.ids),
        products_not_included_filters_params
      )
    end

    render json: records.distinct, each_serializer: ::FilterOptions::ProductSerializer
  end

  private

  def fetch_records(base_query, filters_params)
    query = Finder.new(base_query: base_query, default_sorting_column: 'name', default_sorting_order: 'asc')
    query.add_filters(filters_params) if filters_params.present?
    get_filter_options(query)
  end

  def available_filters_params
    params.permit(
      :name_i_cont, :organization_id_eq, :organization_uid_eq, :users_id_eq, :users_email_eq, :products_id_eq, id_in: [], uid_in: [],
      organization_id_in: [], products_uid_in: [], investment_entities_investments_orders_organization_id_in: []
    )
  end

  def products_not_included_filters_params
    params[:products_not_included]&.permit(:name_i_cont)
  end

  def other_conditions
    params.permit(:organization_products_not_included)
  end

  def base_query
    if params[:account_group_id_eq].present?
      Product.where(organization_id: Client.find(params[:account_group_id_eq]).organization_id)
    else
      Product
    end
  end

  class Finder
    attr_reader :base_query, :default_sorting_column, :default_sorting_order
    
    def initialize(base_query:, default_sorting_column:, default_sorting_order:)
      @base_query = base_query
      @default_sorting_column = default_sorting_column
      @default_sorting_order = default_sorting_order
    end
    
    def add_filters(filter_params)
      filter_params.each do |key, value|
        next if value.blank?
        
        case key.to_s
        when 'name_i_cont'
          @base_query = @base_query.where("name ILIKE ?", "%#{value}%")
        when 'organization_id_eq'
          @base_query = @base_query.where(organization_id: value)
        when 'organization_uid_eq'
          @base_query = @base_query.where(organization_uid: value)
        when 'users_id_eq'
          @base_query = @base_query.where(users_id: value)
        when 'users_email_eq'
          @base_query = @base_query.where(users_email: value)
        when 'products_id_eq'
          @base_query = @base_query.where(products_id: value)
        end
      end
    end
    
    def execute
      @base_query.order("#{@default_sorting_column} #{@default_sorting_order}")
    end
  end
end