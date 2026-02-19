# frozen_string_literal: true

# Users Controller for SnowCapCo registration and user management
# Demonstrates Active Record pluck usage in user analytics and administration
class UsersController < ApplicationController
  before_action :set_user, only: %i[show edit update destroy]
  before_action :require_login, except: %i[new create]
  before_action :require_admin, only: %i[index analytics destroy]

  # GET /users
  # Admin-only view with user analytics using pluck
  def index
    @users = User.all
    
    # Filter users based on parameters
    @users = @users.by_domain(params[:domain]) if params[:domain].present?
    @users = @users.active if params[:status] == 'active'
    @users = @users.inactive if params[:status] == 'inactive'
    @users = @users.recent if params[:recent] == 'true'

    # Pluck usage for admin analytics and dropdowns
    @user_stats = User.analytics_data
    @domain_stats = User.domain_statistics
    
    # Additional pluck usage for admin interface
    @available_domains = User.pluck(:email).map { |email| email.split('@').last }.uniq.sort
    @user_roles = User.pluck(:role).uniq.compact.sort
    @recent_signups = User.recent.pluck(:email, :created_at)
    
    respond_to do |format|
      format.html
      format.json { render json: { users: @users, stats: @user_stats } }
    end
  end

  # GET /users/1
  def show
    # Show user profile with some analytics using pluck
    @user_domain_peers = User.where("email LIKE ?", "%@#{@user.email_domain}%")
                              .where.not(id: @user.id)
                              .pluck(:first_name, :last_name, :email)
  end

  # GET /users/new
  def new
    @user = User.new
    
    # Demonstrate pluck usage for registration form enhancements
    if User.any?
      @popular_domains = User.domain_statistics[:domain_distribution].keys.first(5)
      @recent_users_count = User.recent.count
    end
  end

  # GET /users/1/edit
  def edit
  end

  # POST /users
  def create
    @user = User.new(user_params)

    respond_to do |format|
      if @user.save
        session[:user_id] = @user.id
        format.html { redirect_to root_path, notice: "Welcome to SnowCapCo, #{@user.first_name}! Registration successful." }
        format.json { render :show, status: :created, location: @user }
      else
        # Re-populate form data using pluck if registration fails
        if User.any?
          @popular_domains = User.domain_statistics[:domain_distribution].keys.first(5)
          @recent_users_count = User.recent.count
        end
        
        format.html { render :new, status: :unprocessable_entity }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  # PATCH/PUT /users/1
  def update
    respond_to do |format|
      if @user.update(user_params)
        format.html { redirect_to user_url(@user), notice: 'Profile updated successfully.' }
        format.json { render :show, status: :ok, location: @user }
      else
        format.html { render :edit, status: :unprocessable_entity }
        format.json { render json: @user.errors, status: :unprocessable_entity }
      end
    end
  end

  # DELETE /users/1
  def destroy
    user_name = @user.full_name
    @user.destroy!

    respond_to do |format|
      format.html { redirect_to users_url, notice: "User #{user_name} was successfully deleted." }
      format.json { head :no_content }
    end
  end

  # GET /users/analytics
  # Special endpoint demonstrating various pluck usage patterns for user analytics
  def analytics
    # Comprehensive analytics using multiple pluck patterns
    analytics_data = {
      # Basic pluck usage
      total_users: User.count,
      user_emails: User.pluck(:email),
      
      # Pluck with multiple columns
      user_names: User.pluck(:first_name, :last_name),
      user_locations: User.pluck(:city, :country).compact,
      
      # Pluck with scopes and conditions
      active_user_emails: User.active.pluck(:email),
      recent_signup_data: User.recent.pluck(:email, :created_at),
      
      # Advanced pluck usage
      domain_analysis: User.domain_statistics,
      activity_patterns: User.activity_patterns,
      
      # Pluck for dropdown options
      select_options: User.for_select_options,
      
      # Chained pluck usage (similar to product material filtering)
      users_by_domain: params[:domain].present? ? 
        User.by_domain(params[:domain]).pluck(:email, :first_name, :last_name) : [],
      
      # Complex pluck analysis
      signup_timeline: User.order(:created_at).pluck(:created_at, :email, :role),
      role_distribution: User.pluck(:role).compact.each_with_object(Hash.new(0)) { |role, hash| hash[role] += 1 }
    }

    respond_to do |format|
      format.html { @analytics = analytics_data }
      format.json { render json: analytics_data }
    end
  end

  # GET /users/profile
  def profile
    @user = current_user
    redirect_to new_session_path, alert: 'Please log in to view your profile.' unless @user
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:email, :first_name, :last_name, :password, :password_confirmation, 
                                 :bio, :phone, :city, :country, :role)
  end

  def require_login
    unless current_user
      redirect_to new_session_path, alert: 'Please log in to access this page.'
    end
  end

  def require_admin
    unless current_user&.role == 'admin'
      redirect_to root_path, alert: 'Access denied. Admin privileges required.'
    end
  end
end