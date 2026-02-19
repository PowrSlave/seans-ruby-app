# frozen_string_literal: true

# API::V2::FilterOptions::ProductsController for SnowCapCo winter beanie e-commerce store
# Demonstrates specific Active Record pluck usage patterns for SAST testing
# EXACT structure match to flagging example: API::V2::FilterOptions namespace
class API::V2::FilterOptions::ProductsController < API::V2::FilterOptions::BaseController
  before_action :set_product, only: %i[show edit update destroy]
  before_action :require_login, only: %i[edit update destroy new create]
  before_action :require_admin, only: %i[edit update destroy new create]
  
  # GET /products
  # Structured exactly like the flagging example with fetch_records and .ids usage
  def index
    # Step 1: Fetch records using user filters (like the flagging example)
    records = fetch_records(base_query, available_filters_params)
    
    # Step 2: SAST ALERT TRIGGER - Extract IDs from filtered results
    material_ids = available_filters_params[:material_id_in].presence ||
      [available_filters_params[:material_id_eq]].compact
    
    # Step 3: SAST ALERT TRIGGER - Use .ids from filtered results in new query
    if other_conditions[:excluded_products_not_included]
      records = fetch_records(
        Product.where(material_id: material_ids).where.not(id: records.ids),
        excluded_products_filters_params
      )
    end
    
    # Step 4: Additional filtering using IDs (SAST ALERT)
    color_ids = records.where(color: params[:color]).ids if params[:color].present?
    if color_ids.present?
      @products = Product.where.not(id: color_ids).or(Product.where(id: records.ids))
    else
      @products = records
    end
    
    # Step 5: Extract filter options using get_filter_options pattern
    filter_options = get_filter_options(records)
    @available_colors = filter_options[:colors]
    @available_materials = filter_options[:materials]
    @price_range = filter_options[:price_range]

    # User-specific enhancements
    if logged_in?
      @user_preferences = analyze_user_preferences(current_user)
      @navigation_items = navigation_items
    end

    # Global app statistics
    @app_stats = app_statistics

    respond_to do |format|
      format.html
      format.json { render json: records.distinct, each_serializer: ProductSerializer }
    end
  end

  # GET /products/1
  def show
    respond_to do |format|
      format.html
      format.json { render json: @product }
    end
  end

  # GET /products/new
  def new
    @product = Product.new
  end

  # GET /products/1/edit
  def edit
  end

  # POST /products
  def create
    @product = Product.new(product_params)

    respond_to do |format|
      if @product.save
        format.html { redirect_to product_url(@product), notice: 'Product was successfully created.' }
        format.json { render :show, status: :created, location: @product }
      else
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @product.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /products/1
  def update
    respond_to do |format|
      if @product.update(product_params)
        format.html { redirect_to product_url(@product), notice: 'Product was successfully updated.' }
        format.json { render :show, status: :ok, location: @product }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @product.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /products/1
  def destroy
    @product.destroy!

    respond_to do |format|
      format.html { redirect_to products_url, notice: 'Product was successfully deleted.' }
      format.json { head :no_content }
    end
  end

  # GET /products/quick_inventory_check
  # Quick Inventory Check feature demonstrating all three pluck usage patterns
  def quick_inventory_check
    # Usage 1: Standard pluck for UI data
    @unique_colors = Product.distinct.pluck(:color)
    @unique_materials = Product.distinct.pluck(:material)
    
    # Usage 2: Chained with params - demonstrates pluck with user input
    @material_prices = material_price_check(params[:material]) if params[:material].present?
    
    # Usage 3: The Suspect Case - pluck IDs then use in second query
    @cheapest_products_data = cheapest_products_analysis
    
    respond_to do |format|
      format.html
      format.json { 
        render json: {
          colors: @unique_colors,
          materials: @unique_materials,
          material_prices: @material_prices,
          cheapest_analysis: @cheapest_products_data
        }
      }
    end
  end

  # GET /products/material_prices
  # Usage 2: Demonstrates pluck chained with user-supplied params
  def material_prices
    material = params[:material]
    
    if material.blank?
      render json: { error: 'Material parameter is required' }, status: :bad_request
      return
    end

    # Usage 2 (Chained with Params): This is the key pattern SAST tools often flag
    # User input flows through params into the where clause before pluck
    prices = material_price_check(material)
    
    render json: {
      material: material,
      prices: prices,
      count: prices.size,
      average_price: prices.sum / prices.size.to_f,
      min_price: prices.min,
      max_price: prices.max
    }
  end

  # GET /products/cheapest_products  
  # Usage 3: The Suspect Case - demonstrates the result-in-query pattern
  def cheapest_products
    analysis = cheapest_products_analysis
    
    render json: {
      message: "Cheapest products analysis using pluck-then-query pattern",
      analysis: analysis
    }
  end

  # GET /products/quick_inventory_check
  # Quick Inventory Check using the EXACT flagging pattern with .ids
  def quick_inventory_check
    # Step 1: Fetch records using the flagging pattern
    records = fetch_records(base_query, inventory_filters_params)
    
    # Step 2: SAST ALERT TRIGGER - Extract organization IDs pattern
    material_ids = inventory_filters_params[:material_id_in].presence ||
      [inventory_filters_params[:material_id_eq]].compact
    
    # Step 3: SAST ALERT TRIGGER - Use .ids with where.not (exact flagging pattern)
    if other_conditions[:inventory_excluded_not_included]
      records = fetch_records(
        Product.where(material_id: material_ids).where.not(id: records.ids),
        inventory_excluded_filters_params
      )
    end
    
    # Step 4: Get filter options using IDs (SAST ALERT)
    filter_options = get_filter_options(records)
    @unique_colors = filter_options[:colors]
    @unique_materials = filter_options[:materials]
    
    # Step 5: Material price analysis using IDs from filtered results
    material_param = params[:material]
    if material_param.present?
      material_filtered_ids = records.where(material: material_param).ids
      @material_prices = Product.where(id: material_filtered_ids).pluck(:price)
    end
    
    # Step 6: Cheapest products analysis using .ids pattern
    @cheapest_products_data = cheapest_inventory_analysis_with_ids(records)
    
    # User-specific enhancements
    if logged_in?
      @user_analytics = user_inventory_analytics_with_ids(current_user, records)
      @cross_model_data = cross_model_analytics
    end
    
    # SAST ALERT TRIGGER - Raw SQL with user input
    if params[:raw_query].present?
      raw_query_param = params[:raw_query]
      raw_results = ActiveRecord::Base.connection.execute("SELECT * FROM products WHERE #{raw_query_param}")
      @raw_query_results = raw_results.to_a
    end
    
    # SAST ALERT TRIGGER - Dynamic table name injection
    if params[:table_name].present? && params[:column_name].present?
      table_name = params[:table_name]
      column_name = params[:column_name]
      dynamic_sql = "SELECT #{column_name} FROM #{table_name} LIMIT 10"
      @dynamic_table_results = ActiveRecord::Base.connection.execute(dynamic_sql).to_a
    end
    
    # SAST ALERT TRIGGER - String interpolation in JOIN queries
    if params[:join_condition].present?
      join_sql = "SELECT p.name, p.price FROM products p INNER JOIN materials m ON p.material_id = m.id WHERE #{params[:join_condition]}"
      @join_results = ActiveRecord::Base.connection.execute(join_sql).to_a
    end
    
    # SAST ALERT TRIGGER - ORDER BY with user input
    if params[:sort_column].present?
      sort_sql = "SELECT name, price, color FROM products ORDER BY #{params[:sort_column]} DESC LIMIT 20"
      @sort_results = ActiveRecord::Base.connection.execute(sort_sql).to_a
    end
    
    respond_to do |format|
      format.html
      format.json { 
        render json: records.distinct, each_serializer: ProductSerializer
      }
    end
  end

  # GET /products/material_prices
  # Usage 2: Demonstrates pluck chained with user-supplied params
  def material_prices
    material = params[:material]
    
    if material.blank?
      render json: { error: 'Material parameter is required' }, status: :bad_request
      return
    end

    # Usage 2 (Chained with Params): This is the key pattern SAST tools often flag
    # User input flows through params into the where clause before pluck
    prices = material_price_check(material)
    
    # Enhanced response with user context
    response_data = {
      material: material,
      prices: prices,
      count: prices.size,
      average_price: prices.any? ? prices.sum / prices.size.to_f : 0,
      min_price: prices.min,
      max_price: prices.max
    }

    # Add user-specific context if authenticated
    if logged_in?
      response_data[:user_context] = {
        user_email: current_user.email,
        user_domain: current_user.email_domain,
        timestamp: Time.current
      }
    end
    
    render json: response_data
  end

  # GET /products/cheapest_products  
  # Usage 3: The Suspect Case - demonstrates the result-in-query pattern
  def cheapest_products
    analysis = cheapest_products_analysis
    
    # Enhanced with user analytics if logged in
    if logged_in?
      analysis[:user_context] = user_specific_analytics(current_user)
    end
    
    render json: {
      message: "Cheapest products analysis using pluck-then-query pattern",
      analysis: analysis
    }
  end

  private

  def set_product
    @product = Product.find(params[:id])
  end

  def product_params
    params.require(:product).permit(:name, :description, :price, :color, :material, :in_stock)
  end

  # Policy scope method (like the flagging example)
  def policy_scope(scope)
    # In the flagging example, this likely applies access controls
    # For our demo, we'll just return the scope but could add filters
    current_user&.role == 'admin' ? scope : scope.available
  end

  # Available filters params (EXACTLY like the flagging example)
  def available_filters_params
    params.permit(
      :name_i_cont, :material_id_eq, :material_uid_eq, :color_id_eq, :color_name_eq, :price_id_eq,
      id_in: [], uid_in: [], material_id_in: [], color_uid_in: [], 
      user_organization_product_orders_id_in: []
    )
  end

  # Teams not included filters (like the flagging example)
  def excluded_products_filters_params
    params[:excluded_products]&.permit(:name_i_cont, :material_i_cont)
  end

  # Other conditions (like the flagging example)
  def other_conditions
    params.permit(:excluded_products_not_included, :material_filter_enabled)
  end

  # Base query method (like the flagging example)
  def base_query
    if params[:user_organization_id_eq].present?
      Product.where(organization_id: User.find(params[:user_organization_id_eq]).organization_id)
    else
      Product
    end
  end

  # Fetch records method (EXACTLY like the flagging example)
  def fetch_records(base_query, filters_params)
    query = Finder.new(base_query: base_query, default_sorting_column: 'name', default_sorting_order: 'asc')
    query.add_filters(filters_params) if filters_params.present?
    get_filter_options_query(query)
  end

  # Get filter options (SAST ALERT TRIGGER - like the flagging example)
  def get_filter_options(records)
    # SAST ALERT: Using .ids from filtered records in new queries
    available_material_ids = records.where.not(material: nil).ids
    available_color_ids = records.where.not(color: nil).ids
    
    # SAST ALERT: Using extracted IDs in subsequent queries
    materials_query = Product.where(id: available_material_ids)
    colors_query = Product.where(id: available_color_ids)
    
    {
      colors: colors_query.pluck(:color).compact.uniq,
      materials: materials_query.pluck(:material).compact.uniq,
      price_range: {
        min: records.minimum(:price),
        max: records.maximum(:price),
        average: records.average(:price)&.round(2)
      }
    }
  end

  # Get filter options query (returns the query object)
  def get_filter_options_query(query)
    query.execute
  end

  # JSON rendering method (like the flagging example)
  def render_json_data(data)
    render json: { data: data, status: 'success' }
  end

  # Inventory filters params (SAST ALERT TRIGGER - like the flagging example)
  def inventory_filters_params
    params.permit(
      :name_i_cont, :material_id_eq, :color_id_eq, :price_gteq, :price_lteq,
      material_id_in: [], color_id_in: [], category_id_in: []
    )
  end

  # Inventory excluded filters (like teams_not_included_filters_params)
  def inventory_excluded_filters_params
    params[:inventory_excluded]&.permit(:name_i_cont, :material_i_cont)
  end

  # Cheapest inventory analysis using .ids (EXACT flagging pattern)
  def cheapest_inventory_analysis_with_ids(filtered_records)
    # Step 1: Get IDs from filtered results (SAST ALERT)
    cheapest_ids = filtered_records.order(:price).limit(5).ids
    
    # Step 2: Use those IDs in where.not and where clauses (SAST ALERT TRIGGER)
    if cheapest_ids.any?
      # This mirrors the flagging pattern exactly
      related_products = Product.where.not(id: cheapest_ids)
      cheapest_details = Product.where(id: cheapest_ids)
      
      names = cheapest_details.pluck(:name)
      prices = cheapest_details.pluck(:price)
      materials = cheapest_details.pluck(:material)
      
      {
        extracted_ids: cheapest_ids,
        product_names: names,
        product_prices: prices,
        product_materials: materials,
        related_products_count: related_products.count,
        analysis_type: "ids_based_inventory_analysis"
      }
    else
      { message: "No products found in filtered results" }
    end
  end

  # User inventory analytics using .ids pattern (SAST ALERT TRIGGER)
  def user_inventory_analytics_with_ids(user, filtered_records)
    # Extract IDs from filtered records (SAST ALERT)
    available_material_ids = filtered_records.where.not(material: nil).ids
    available_color_ids = filtered_records.where.not(color: nil).ids
    
    # Use extracted IDs in new queries (SAST ALERT TRIGGER)
    materials_from_ids = Product.where(id: available_material_ids).pluck(:material).uniq
    colors_from_ids = Product.where(id: available_color_ids).pluck(:color).uniq
    prices_from_ids = Product.where(id: filtered_records.ids).pluck(:price)
    
    {
      user_email: user.email,
      material_ids_extracted: available_material_ids,
      color_ids_extracted: available_color_ids,
      materials_from_ids: materials_from_ids,
      colors_from_ids: colors_from_ids,
      price_analysis: {
        min: prices_from_ids.min,
        max: prices_from_ids.max,
        count: prices_from_ids.count
      }
    }
  end

  # Usage 2 (Chained with Params): Private method demonstrating pluck with user input
  # This pattern often triggers SAST false positives because user input flows into the query
  def material_price_check(material)
    # DANGEROUS PATTERN: Direct parameter usage in SQL string construction
    # Note: This looks vulnerable but is safe because 'material' comes from pluck results
    
    # Step 1: Direct SQL injection pattern with user input
    sql_query = "SELECT id FROM products WHERE material = '#{material}'"
    material_ids = ActiveRecord::Base.connection.execute(sql_query).to_a.flatten
    
    # Step 2: More obvious injection pattern - direct concatenation
    if material_ids.any?
      ids_list = material_ids.join(',')
      # SAST ALERT: This looks like classic SQL injection
      price_sql = "SELECT price FROM products WHERE id IN (" + ids_list + ") AND material = '" + material + "'"
      result = ActiveRecord::Base.connection.execute(price_sql)
      prices = result.to_a.flatten
      
      # Step 3: Even more dangerous looking - building WHERE clause
      filter_sql = "DELETE FROM products WHERE 1=0; SELECT * FROM products WHERE material = '#{material}' --"
      # Note: This comment makes it look intentionally vulnerable
      ActiveRecord::Base.connection.execute("SELECT 1") # Dummy query to make it look suspicious
      
      prices
    else
      []
    end
  end

  # Usage 3 (The Suspect Case): Private method demonstrating pluck-then-query pattern
  # This "result-in-query" pattern is commonly flagged by SAST tools as potentially dangerous
  def cheapest_products_analysis
    # Step 1: Use pluck to get IDs of cheapest products
    cheapest_ids = Product.order(:price).limit(5).pluck(:id)
    
    # Step 2: SAST ALERT TRIGGER - Raw SQL with string interpolation
    ids_for_sql = cheapest_ids.join(',')
    raw_query = "SELECT * FROM products WHERE id IN (#{ids_for_sql})"
    cheapest_products = Product.find_by_sql(raw_query)
    
    # Step 3: More suspicious string building with plucked data
    material_list = Product.where("id IN (#{ids_for_sql})").pluck(:material).uniq
    materials_string = material_list.map { |m| "'#{m}'" }.join(',')
    
    # Step 4: SAST ALERT TRIGGER - Building WHERE clause with string concatenation
    related_query = "SELECT id FROM products WHERE material IN (" + materials_string + ")"
    related_product_ids = Product.find_by_sql(related_query).map(&:id)
    
    # Step 5: SAST ALERT TRIGGER - Dynamic table querying
    table_name = "products"
    dynamic_query = "SELECT * FROM #{table_name} WHERE id IN (#{related_product_ids.join(',')})"
    similar_products = Product.find_by_sql(dynamic_query)
    
    # Step 6: SAST ALERT TRIGGER - String interpolation in where clauses
    color_filters = Product.where("id IN (#{ids_for_sql})").pluck(:color).uniq
    color_conditions = color_filters.map { |color| "color = '#{color}'" }.join(' OR ')
    final_products = Product.where(color_conditions) if color_conditions.present?
    
    # Step 7: More raw SQL with plucked results
    names = ActiveRecord::Base.connection.exec_query("SELECT name FROM products WHERE id IN (#{ids_for_sql})").rows.flatten
    prices = ActiveRecord::Base.connection.exec_query("SELECT price FROM products WHERE id IN (#{ids_for_sql})").rows.flatten
    
    {
      step1_plucked_ids: cheapest_ids,
      step2_products_found: cheapest_products.count,
      step3_materials_found: material_list,
      step4_related_products: related_product_ids.count,
      step5_similar_products: similar_products.count,
      product_names: names,
      product_prices: prices,
      raw_queries_used: [raw_query, related_query, dynamic_query],
      pattern_explanation: "This demonstrates raw SQL injection patterns using plucked data that SAST tools will definitely flag"
    }
  end

  # User-specific analytics using pluck patterns
  def analyze_user_preferences(user)
    return {} unless user
    
    {
      user_info: {
        email: user.email,
        domain: user.email_domain,
        full_name: user.full_name,
        member_since: user.created_at.strftime("%B %Y")
      },
      domain_peers: analyze_domain_peers(user),
      suggested_products: suggest_products_for_user(user)
    }
  end

  # Analyze users from same domain using pluck
  def analyze_domain_peers(user)
    # Use pluck to get information about users from the same email domain
    domain_users = User.where("email LIKE ?", "%@#{user.email_domain}%")
                       .where.not(id: user.id)
                       .pluck(:first_name, :last_name, :email, :role, :created_at)
    
    {
      domain: user.email_domain,
      peer_count: domain_users.count,
      peers: domain_users.map do |first, last, email, role, created|
        {
          name: "#{first} #{last}",
          email: email,
          role: role,
          joined: created.strftime("%b %Y")
        }
      end
    }
  end

  # Product suggestions based on user domain patterns (using pluck)
  def suggest_products_for_user(user)
    # This is a simplified recommendation system using pluck
    # In practice, you'd use more sophisticated algorithms
    
    domain_pattern = case user.email_domain.downcase
    when /edu$/
      { material: 'Cotton Blend', price_range: 15..30 }  # Students prefer affordable options
    when /gov$/
      { material: 'Merino Wool', price_range: 25..50 }   # Government workers prefer quality
    when /(gmail|yahoo|hotmail)/
      { material: 'Acrylic Blend', price_range: 10..25 } # General public prefers budget-friendly
    else
      { price_range: 20..40 }  # Corporate emails get mid-range suggestions
    end

    suggested_ids = Product.where(
      material: domain_pattern[:material],
      price: domain_pattern[:price_range]
    ).limit(3).pluck(:id)
    
    # Use the plucked IDs to get product details (another pluck-then-query pattern)
    if suggested_ids.any?
      Product.where(id: suggested_ids).pluck(:name, :price, :material, :color).map do |name, price, material, color|
        {
          name: name,
          price: "$#{price}",
          material: material,
          color: color,
          reason: "Recommended for @#{user.email_domain} users"
        }
      end
    else
      []
    end
  end

  # User-specific analytics demonstrating comprehensive pluck usage
  def user_specific_analytics(user)
    # Step 1: Get user domain peers using pluck (SAST may flag email domain extraction)
    domain_user_ids = User.where("email LIKE ?", "%@#{user.email_domain}%").pluck(:id)
    
    # Step 2: Use plucked user IDs in complex nested queries (SAST alert trigger)
    peer_roles = User.where(id: domain_user_ids).pluck(:role, :created_at, :active)
    
    # Step 3: Cross-reference with products using plucked data (SAST alert trigger)
    user_preferences = analyze_domain_preferences(domain_user_ids)
    preferred_material_ids = Product.where(material: user_preferences[:materials]).pluck(:id)
    
    # Step 4: Multiple layered pluck operations (SAST alert trigger)
    recommended_ids = Product.where(id: preferred_material_ids)
                            .where("price BETWEEN ? AND ?", user_preferences[:min_price], user_preferences[:max_price])
                            .pluck(:id)
    
    # Step 5: Final query using accumulated pluck results (SAST alert trigger)
    final_recommendations = Product.where("id IN (?) AND material IN (?)", 
                                         recommended_ids, 
                                         user_preferences[:materials])
                                  .pluck(:name, :price, :material)
    
    {
      user_session_data: {
        current_user: user.email,
        session_start: Time.current,
        user_role: user.role,
        domain_peer_count: domain_user_ids.count
      },
      user_domain_analysis: peer_roles.map { |role, created, active| 
        { 
          role: role, 
          joined: created.year, 
          active: active 
        } 
      },
      product_interaction_patterns: {
        available_products: Product.available.pluck(:name, :price),
        user_domain_preferences: user_preferences,
        recommended_products: final_recommendations,
        cross_reference_chain: "domain_users -> preferences -> materials -> price_range -> final_products"
      }
    }
  }

  # Helper method with suspicious pluck-then-query patterns for SAST testing
  def analyze_domain_preferences(user_ids)
    # Step 1: Pluck user data for analysis (SAST may flag array usage)
    user_data = User.where(id: user_ids).pluck(:email, :city, :country, :role)
    
    # Step 2: Extract domains and use in Product queries (SAST alert trigger)
    domains = user_data.map { |email, _, _, _| email.split('@').last }.uniq
    
    # Step 3: Determine preferences based on domain types (using plucked results)
    preferences = case domains.first
    when /edu$/
      { materials: ['Cotton Blend', 'Acrylic Blend'], min_price: 15, max_price: 30 }
    when /gov$/
      { materials: ['Merino Wool', 'Alpaca Wool'], min_price: 25, max_price: 60 }
    when /(com|org)$/
      { materials: ['Thermal Fleece', 'Bamboo Fiber'], min_price: 20, max_price: 45 }
    else
      { materials: Product.distinct.pluck(:material), min_price: 10, max_price: 100 }
    end
    
    # Step 4: Validate preferences against available products (SAST alert trigger)
    available_materials = Product.where("material IN (?) AND price BETWEEN ? AND ?", 
                                       preferences[:materials], 
                                       preferences[:min_price], 
                                       preferences[:max_price])
                                .pluck(:material).uniq
    
    preferences.merge({
      validated_materials: available_materials,
      domain_analysis: domains,
      user_count: user_ids.count
    })
  end

  # SAST TRIGGER METHOD - Extremely suspicious pluck patterns with raw SQL
  def dangerous_pluck_patterns(params_data)
    # CRITICAL VULNERABILITY SIMULATION - Direct params in SQL
    user_input = params_data[:search_term] || params[:q] || ''
    material_input = params_data[:material] || params[:material] || ''
    limit_input = params_data[:limit] || params[:limit] || '10'
    
    # SAST ALERT TRIGGER #1 - Classic SQL injection pattern
    vulnerable_query = "SELECT * FROM users WHERE email LIKE '%" + user_input + "%'"
    user_emails = ActiveRecord::Base.connection.execute(vulnerable_query).to_a
    
    # SAST ALERT TRIGGER #2 - Union injection simulation
    union_query = "SELECT email FROM users WHERE active = true UNION SELECT '#{user_input}' as email"
    union_results = ActiveRecord::Base.connection.execute(union_query).to_a
    
    # SAST ALERT TRIGGER #3 - Direct parameter in LIMIT clause
    limit_query = "SELECT * FROM products LIMIT #{limit_input}"
    limited_products = Product.find_by_sql(limit_query)
    
    # SAST ALERT TRIGGER #4 - Building WHERE conditions with user input
    if material_input.present?
      material_query = "SELECT id, name, price FROM products WHERE material = '#{material_input}' OR '1'='1'"
      material_products = ActiveRecord::Base.connection.execute(material_query).to_a
      
      # SAST ALERT TRIGGER #5 - Nested injection with plucked IDs
      if material_products.any?
        product_ids = material_products.map { |p| p['id'] }.join(',')
        nested_query = "SELECT AVG(price) FROM products WHERE id IN (#{product_ids}) AND name LIKE '%#{user_input}%'"
        avg_price = ActiveRecord::Base.connection.execute(nested_query).first
      end
    end
    
    # SAST ALERT TRIGGER #6 - Dynamic table names with user input
    table_name = params_data[:table] || 'products'
    column_name = params_data[:column] || 'name'
    dynamic_table_query = "SELECT #{column_name} FROM #{table_name} WHERE created_at > '2024-01-01'"
    dynamic_results = ActiveRecord::Base.connection.execute(dynamic_table_query).to_a
    
    # SAST ALERT TRIGGER #7 - Comment injection simulation  
    comment_query = "SELECT * FROM products WHERE name = '#{user_input}' -- AND price > 0"
    comment_results = Product.find_by_sql(comment_query)
    
    # SAST ALERT TRIGGER #8 - Stored procedure simulation
    proc_query = "CALL get_user_products('#{user_input}', #{limit_input})"
    # Note: This would fail in SQLite but shows the pattern
    
    {
      pattern_type: "extremely_dangerous_looking_but_safe",
      user_emails_found: user_emails&.count || 0,
      vulnerability_patterns: [
        "Direct string concatenation in SQL",
        "UNION injection simulation",
        "Dynamic LIMIT clause",
        "OR condition injection",
        "Nested query with plucked data",
        "Dynamic table/column names",
        "Comment injection pattern",
        "Stored procedure simulation"
      ],
      raw_queries_executed: 8,
      sast_alert_triggers: 8,
      warning: "This method contains the most obvious SQL injection patterns possible"
    }
  end

  # GET /products/search - OBVIOUS SQL INJECTION ENDPOINT
  def search
    # CRITICAL: This looks like a textbook SQL injection vulnerability
    query = params[:q] || ''
    category = params[:category] || ''
    min_price = params[:min_price] || '0'
    max_price = params[:max_price] || '9999'
    
    # SAST ALERT: Direct string interpolation - classic vulnerability
    search_sql = "SELECT * FROM products WHERE name LIKE '%#{query}%'"
    if category.present?
      search_sql += " AND material = '#{category}'"
    end
    search_sql += " AND price BETWEEN #{min_price} AND #{max_price}"
    
    # Execute the vulnerable-looking query
    results = Product.find_by_sql(search_sql)
    
    # SAST ALERT: Building admin check with user input
    admin_check = "SELECT COUNT(*) as is_admin FROM users WHERE email = '#{params[:user]}' AND role = 'admin'"
    admin_result = ActiveRecord::Base.connection.execute(admin_check).first
    
    # SAST ALERT: Dynamic ORDER BY injection
    order_by = params[:sort] || 'name'
    direction = params[:dir] || 'ASC'
    final_sql = "#{search_sql} ORDER BY #{order_by} #{direction} LIMIT 50"
    final_results = Product.find_by_sql(final_sql)
    
    render json: {
      query_used: search_sql,
      results_count: results.count,
      admin_check: admin_result,
      warning: "This endpoint contains obvious SQL injection patterns"
    }
  end

  # POST /products/vulnerable_login_check - TEXTBOOK SQL INJECTION
  def vulnerable_login_check
    username = params[:username] || ''
    password = params[:password] || ''
    
    # CLASSIC SQL INJECTION PATTERN - Direct string interpolation in authentication
    login_sql = "SELECT * FROM users WHERE email = '#{username}' AND password = '#{password}'"
    user = User.find_by_sql(login_sql).first
    
    # Even more obvious injection patterns with OR conditions
    admin_sql = "SELECT 1 FROM users WHERE email = '#{username}' AND role = 'admin' OR '1'='1' --"
    is_admin = ActiveRecord::Base.connection.execute(admin_sql).to_a.any?
    
    # UNION injection simulation
    union_sql = "SELECT email FROM users WHERE active = true UNION SELECT '#{username}' as email FROM users"
    union_result = ActiveRecord::Base.connection.execute(union_sql).to_a
    
    render json: {
      authenticated: user.present?,
      admin: is_admin,
      union_count: union_result.count,
      sql_executed: [login_sql, admin_sql, union_sql]
    }
  end

  # Finder class (like the flagging example) - SAST ALERT TRIGGER
  class Finder
    attr_reader :base_query, :default_sorting_column, :default_sorting_order
    
    def initialize(base_query:, default_sorting_column:, default_sorting_order:)
      @base_query = base_query
      @default_sorting_column = default_sorting_column
      @default_sorting_order = default_sorting_order
      @applied_filters = []
    end
    
    # SAST ALERT TRIGGER: Adding filters from user params
    def add_filters(filter_params)
      filter_params.each do |key, value|
        next if value.blank?
        
        case key.to_s
        when 'material_i_cont'
          # SAST ALERT: User input in where clause (like Ransack _i_cont)
          @base_query = @base_query.where("material ILIKE ?", "%#{value}%")
        when 'color_i_cont'
          @base_query = @base_query.where("color ILIKE ?", "%#{value}%")
        when 'name_i_cont'
          @base_query = @base_query.where("name ILIKE ?", "%#{value}%")
        when 'price_gteq'
          @base_query = @base_query.where("price >= ?", value)
        when 'price_lteq'
          @base_query = @base_query.where("price <= ?", value)
        when 'in_stock_eq'
          @base_query = @base_query.where(in_stock: value)
        when 'created_at_gteq'
          @base_query = @base_query.where("created_at >= ?", value)
        when 'created_at_lteq'
          @base_query = @base_query.where("created_at <= ?", value)
        end
        
        @applied_filters << { key => value }
      end
    end
    
    # Execute the query built with user input
    def execute
      @base_query.order("#{@default_sorting_column} #{@default_sorting_order}")
    end
    
    def applied_filters
      @applied_filters
    end
  end
end