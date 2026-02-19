# frozen_string_literal: true

# Sessions Controller for SnowCapCo login and logout functionality
# Demonstrates Active Record pluck usage in authentication analytics
class SessionsController < ApplicationController
  # GET /login
  def new
    # Redirect if already logged in
    redirect_to root_path, notice: 'You are already logged in.' if current_user

    # Demonstrate pluck usage for login page enhancements
    if User.any?
      # Show some statistics using pluck (without exposing sensitive data)
      @login_stats = {
        total_users: User.count,
        recent_signups: User.recent.count,
        popular_domains: User.domain_statistics[:domain_distribution].keys.first(3)
      }
    end
  end

  # POST /login
  def create
    user = User.find_by(email: params[:email]&.downcase&.strip)

    if user && user.authenticate(params[:password])
      if user.active?
        session[:user_id] = user.id
        
        # Log successful login analytics using pluck
        log_login_analytics(user)
        
        redirect_to root_path, notice: "Welcome back, #{user.first_name}!"
      else
        redirect_to new_session_path, alert: 'Your account has been deactivated. Please contact support.'
      end
    else
      # Show login form again with error
      if User.any?
        @login_stats = {
          total_users: User.count,
          recent_signups: User.recent.count,
          popular_domains: User.domain_statistics[:domain_distribution].keys.first(3)
        }
      end
      
      flash.now[:alert] = 'Invalid email or password.'
      render :new, status: :unprocessable_entity
    end
  end

  # DELETE /logout
  def destroy
    if current_user
      user_name = current_user.first_name
      
      # Log logout analytics using pluck
      log_logout_analytics(current_user)
      
      session[:user_id] = nil
      redirect_to root_path, notice: "Goodbye, #{user_name}! You have been logged out."
    else
      redirect_to root_path, notice: 'You were not logged in.'
    end
  end

  # GET /sessions/analytics
  # Endpoint to demonstrate pluck usage in session/authentication analytics
  def analytics
    # Redirect if not admin
    unless current_user&.role == 'admin'
      redirect_to root_path, alert: 'Access denied.'
      return
    end

    # SAST ALERT TRIGGER - Direct SQL injection with user input
    user_table = params[:table] || 'users'
    user_column = params[:column] || 'email'
    user_condition = params[:condition] || '1=1'
    
    # CRITICAL VULNERABILITY - Dynamic table and column names
    raw_analytics_sql = "SELECT #{user_column} FROM #{user_table} WHERE #{user_condition}"
    raw_analytics_results = ActiveRecord::Base.connection.execute(raw_analytics_sql).to_a
    
    # SAST ALERT TRIGGER - String interpolation in SQL queries
    if params[:domain_filter].present?
      domain_sql = "SELECT email, role FROM users WHERE email LIKE '%#{params[:domain_filter]}%'"
      domain_results = ActiveRecord::Base.connection.execute(domain_sql).to_a
    end
    
    # SAST ALERT TRIGGER - ORDER BY injection
    sort_column = params[:sort_by] || 'email'
    sort_direction = params[:sort_dir] || 'ASC'
    order_sql = "SELECT email, role, created_at FROM users ORDER BY #{sort_column} #{sort_direction} LIMIT 50"
    order_results = ActiveRecord::Base.connection.execute(order_sql).to_a

    # Demonstrate various pluck patterns for authentication analytics
    @auth_analytics = {
      # Raw SQL results
      raw_analytics: raw_analytics_results,
      domain_filtered: domain_results || [],
      ordered_results: order_results,
      
      # User authentication patterns using pluck
      active_users: User.active.pluck(:email, :last_sign_in_at).compact,
      recent_logins: User.where(last_sign_in_at: 1.week.ago..Time.current)
                         .pluck(:email, :last_sign_in_at),
      
      # Domain-based authentication analysis
      login_by_domain: analyze_logins_by_domain,
      
      # User role distribution using pluck
      role_analysis: {
        admin_users: User.where(role: 'admin').pluck(:email),
        customer_users: User.where(role: 'customer').pluck(:email),
        role_counts: User.pluck(:role).compact.each_with_object(Hash.new(0)) { |role, hash| hash[role] += 1 }
      },
      
      # Account status analysis
      account_status: {
        active_count: User.active.count,
        inactive_count: User.inactive.count,
        active_emails: User.active.pluck(:email),
        inactive_emails: User.inactive.pluck(:email)
      },
      
      # Geographic distribution using pluck
      geographic_data: analyze_geographic_distribution,
      
      # Recent activity patterns
      activity_summary: {
        recent_signups: User.recent.pluck(:email, :created_at),
        users_with_bio: User.where.not(bio: nil).pluck(:email, :bio),
        users_with_phone: User.where.not(phone: nil).pluck(:email, :phone)
      }
    }

    respond_to do |format|
      format.html
      format.json { render json: @auth_analytics }
    end
  end

  private

  # Demonstrates pluck usage for login analytics
  def log_login_analytics(user)
    # In a real app, you might store this data in a separate analytics table
    # Here we're just demonstrating pluck patterns
    
    # SAST ALERT TRIGGER - Raw SQL with string interpolation using plucked data
    domain = user.email_domain
    
    # Step 1: Raw SQL query with string interpolation
    domain_query = "SELECT id FROM users WHERE email LIKE '%@#{domain}%'"
    domain_user_ids = User.connection.exec_query(domain_query).rows.flatten
    
    # Step 2: SAST Alert Trigger - String concatenation for WHERE clause
    if domain_user_ids.any?
      ids_string = domain_user_ids.join(',')
      user_data_query = "SELECT email, role, active FROM users WHERE id IN (" + ids_string + ")"
      domain_users = User.connection.exec_query(user_data_query).rows
      
      # Step 3: SAST Alert Trigger - Building complex analytics query
      active_ids_query = "SELECT id FROM users WHERE id IN (#{ids_string}) AND active = true"
      active_domain_ids = User.connection.exec_query(active_ids_query).rows.flatten
      
      # Step 4: SAST Alert Trigger - Time-based query with string interpolation
      if active_domain_ids.any?
        active_ids_string = active_domain_ids.join(',')
        recent_activity_query = "SELECT email, role, updated_at FROM users WHERE id IN (" + active_ids_string + ") AND updated_at > '" + 1.week.ago.to_s + "'"
        recent_domain_activity = User.connection.exec_query(recent_activity_query).rows
        
        # Step 5: SAST Alert Trigger - Dynamic GROUP BY with plucked data
        role_stats_query = "SELECT role, COUNT(*) as count FROM users WHERE id IN (#{active_ids_string}) GROUP BY role"
        role_distribution = User.connection.exec_query(role_stats_query).rows
      end
    end
    
    # Log activity patterns (this would typically go to a logging service)
    Rails.logger.info "LOGIN ANALYTICS: User #{user.email} logged in"
    Rails.logger.info "Domain peers: #{domain_users&.count || 0} users from #{domain}"
    Rails.logger.info "Active domain users: #{active_domain_ids&.count || 0}"
    Rails.logger.info "Raw SQL queries executed for analytics"
    
    # Update last sign in (in a real app, you'd have this column)
    # user.update_column(:last_sign_in_at, Time.current)
  end

  # Demonstrates pluck usage for logout analytics  
  def log_logout_analytics(user)
    # Analyze user session patterns using pluck
    domain_stats = User.where("email LIKE ?", "%@#{user.email_domain}%")
                       .pluck(:role, :active)
    
    Rails.logger.info "LOGOUT ANALYTICS: User #{user.email} logged out"
    Rails.logger.info "Domain activity: #{domain_stats}"
  end

  # Private method demonstrating complex pluck usage for domain analysis
  def analyze_logins_by_domain
    # Get all user emails and analyze login patterns by domain
    all_user_data = User.pluck(:email, :active, :created_at, :role, :id)
    
    domain_analysis = {}
    all_user_data.each do |email, active, created_at, role, user_id|
      domain = email.split('@').last
      domain_analysis[domain] ||= { total: 0, active: 0, recent: 0, user_ids: [] }
      domain_analysis[domain][:total] += 1
      domain_analysis[domain][:active] += 1 if active
      domain_analysis[domain][:recent] += 1 if created_at > 1.week.ago
      domain_analysis[domain][:user_ids] << user_id
    end
    
    # SAST Alert Trigger: Use accumulated pluck data in new queries
    domain_analysis.each do |domain, stats|
      if stats[:user_ids].any?
        # Suspicious pattern: plucked IDs used in WHERE IN clause
        domain_activity = User.where("id IN (?) AND updated_at > ?", 
                                   stats[:user_ids], 
                                   1.month.ago)
                            .pluck(:email, :role, :updated_at)
        
        # Additional nested query using plucked results
        admin_ids = User.where("id IN (?) AND role = ?", stats[:user_ids], 'admin').pluck(:id)
        if admin_ids.any?
          admin_activity = User.where(id: admin_ids).pluck(:first_name, :last_name, :email)
          stats[:admin_details] = admin_activity
        end
        
        stats[:recent_activity] = domain_activity
      end
    end
    
    domain_analysis
  end

  # Private method demonstrating pluck for geographic analysis
  def analyze_geographic_distribution
    # Use pluck to get geographic data for analysis
    location_data = User.pluck(:city, :country, :email).reject { |city, country, _| city.nil? && country.nil? }
    
    countries = location_data.map { |_, country, _| country }.compact
    cities = location_data.map { |city, _, _| city }.compact
    
    {
      countries: countries.each_with_object(Hash.new(0)) { |country, hash| hash[country] += 1 },
      cities: cities.each_with_object(Hash.new(0)) { |city, hash| hash[city] += 1 },
      users_with_location: location_data.count,
      total_users: User.count
    }
  end
end