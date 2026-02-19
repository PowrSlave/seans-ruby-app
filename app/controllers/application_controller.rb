# frozen_string_literal: true

# Application Controller with authentication helpers
# Demonstrates Active Record pluck usage in authentication and session management
class ApplicationController < ActionController::Base
  protect_from_forgery with: :exception
  
  # Make authentication helpers available to all controllers and views
  helper_method :current_user, :logged_in?, :require_login, :admin_user?
  
  # Current user method with session management
  def current_user
    @current_user ||= User.find(session[:user_id]) if session[:user_id]
  rescue ActiveRecord::RecordNotFound
    session[:user_id] = nil
    nil
  end

  # Check if user is logged in
  def logged_in?
    !!current_user
  end

  # Check if current user is admin
  def admin_user?
    current_user&.role == 'admin'
  end

  # Require authentication for actions
  def require_login
    unless logged_in?
      store_location
      redirect_to new_session_path, alert: 'Please log in to access this page.'
    end
  end

  # Require admin privileges
  def require_admin
    unless admin_user?
      redirect_to root_path, alert: 'Access denied. Admin privileges required.'
    end
  end

  # Store the current location for redirect after login
  def store_location
    session[:forwarding_url] = request.original_url if request.get?
  end

  # Redirect to stored location or default
  def redirect_back_or(default)
    redirect_to(session[:forwarding_url] || default)
    session.delete(:forwarding_url)
  end

  # Global application statistics using pluck (available to all controllers)
  def app_statistics
    return @app_statistics if defined?(@app_statistics)
    
    @app_statistics = {
      # Product statistics using pluck
      products: {
        total: Product.count,
        in_stock: Product.available.count,
        materials: Product.distinct.pluck(:material).count,
        colors: Product.distinct.pluck(:color).count,
        price_range: {
          min: Product.minimum(:price),
          max: Product.maximum(:price)
        }
      },
      
      # User statistics using pluck (if users exist)
      users: if User.table_exists?
        {
          total: User.count,
          active: User.active.count,
          recent_signups: User.recent.count,
          domains: User.pluck(:email).map { |email| email.split('@').last }.uniq.count
        }
      else
        {}
      end
    }
  end

  # Helper method for navigation based on authentication status
  def navigation_items
    items = [
      { name: 'Products', path: products_path },
      { name: 'Quick Inventory', path: quick_inventory_check_products_path }
    ]

    if logged_in?
      items += [
        { name: 'Profile', path: users_profile_path },
        { name: 'Logout', path: destroy_session_path, method: :delete }
      ]
      
      # Add admin-only items
      if admin_user?
        items += [
          { name: 'Users', path: users_path },
          { name: 'Analytics', path: users_analytics_path },
          { name: 'Sessions', path: session_analytics_path }
        ]
      end
    else
      items += [
        { name: 'Login', path: new_session_path },
        { name: 'Sign Up', path: new_user_path }
      ]
    end

    items
  end

  # Analytics method demonstrating cross-model pluck usage
  def cross_model_analytics
    return {} unless User.table_exists? && Product.table_exists?
    
    # Demonstrate pluck usage across different models for comprehensive analytics
    {
      # User-Product interaction patterns (simulated)
      user_domains_vs_product_materials: {
        user_domains: User.pluck(:email).map { |email| email.split('@').last }.uniq,
        product_materials: Product.distinct.pluck(:material)
      },
      
      # Price analysis vs user activity
      price_vs_user_patterns: {
        expensive_products: Product.where('price > ?', 50).pluck(:name, :price),
        affordable_products: Product.where('price < ?', 25).pluck(:name, :price),
        user_signup_timeline: User.order(:created_at).limit(10).pluck(:email, :created_at)
      },
      
      # Geographic and product distribution
      distribution_analysis: {
        user_countries: User.pluck(:country).compact.uniq,
        product_colors: Product.distinct.pluck(:color),
        recent_activity: {
          new_users: User.recent.pluck(:first_name, :email),
          in_stock_products: Product.available.pluck(:name)
        }
      }
    }
  end

  private

  # Log authentication events with pluck-based analytics
  def log_auth_event(event_type, user = nil)
    return unless Rails.logger
    
    user ||= current_user
    return unless user
    
    # Use pluck to gather contextual data for logging
    context = {
      event: event_type,
      user_id: user.id,
      user_email: user.email,
      timestamp: Time.current,
      session_data: session.keys
    }
    
    # Add domain-based context using pluck
    domain_peers = User.where("email LIKE ?", "%@#{user.email_domain}%")
                       .where.not(id: user.id)
                       .pluck(:email, :role)
    
    context[:domain_context] = {
      domain: user.email_domain,
      peers_count: domain_peers.count,
      peer_roles: domain_peers.map(&:last).uniq
    }
    
    Rails.logger.info "AUTH_EVENT: #{context.to_json}"
  end
end