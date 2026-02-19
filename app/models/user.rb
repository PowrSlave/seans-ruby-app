# frozen_string_literal: true

# User model for SnowCapCo authentication system
# Demonstrates Active Record pluck usage in user management and analytics
class User < ActiveRecord::Base
  establish_connection :primary
  
  has_secure_password

  validates :email, presence: true, uniqueness: { case_sensitive: false }, 
                    format: { with: URI::MailTo::EMAIL_REGEXP, message: 'must be a valid email address' }
  validates :first_name, presence: true, length: { minimum: 2, maximum: 50 }
  validates :last_name, presence: true, length: { minimum: 2, maximum: 50 }
  validates :password, length: { minimum: 6 }, if: -> { new_record? || !password.nil? }

  # Normalize email to lowercase before saving
  before_save :normalize_email

  # Scopes for user analytics and filtering
  scope :active, -> { where(active: true) }
  scope :inactive, -> { where(active: false) }
  scope :recent, -> { where(created_at: 1.week.ago..Time.current) }
  scope :by_domain, ->(domain) { where("email LIKE ?", "%@#{domain}%") if domain.present? }

  # Instance methods
  def full_name
    "#{first_name} #{last_name}"
  end

  def email_domain
    email.split('@').last
  end

  def initials
    "#{first_name.first}#{last_name.first}".upcase
  end

  # Class methods using pluck for analytics (demonstrates pluck usage)
  def self.analytics_data
    {
      # Standard pluck usage for user statistics
      total_users: count,
      active_users: active.count,
      user_emails: pluck(:email),
      unique_domains: pluck(:email).map { |email| email.split('@').last }.uniq,
      recent_signups: recent.count,
      user_initials: pluck(:first_name, :last_name).map { |first, last| "#{first.first}#{last.first}".upcase }
    }
  end

  # Demonstrates pluck with email domain analysis
  def self.domain_statistics
    # Using pluck to get all emails, then analyzing domains
    all_emails = pluck(:email)
    domains = all_emails.map { |email| email.split('@').last }
    
    domain_counts = domains.each_with_object(Hash.new(0)) { |domain, hash| hash[domain] += 1 }
    
    # SAST ALERT TRIGGER - Raw SQL with string interpolation using plucked data
    domain_user_mapping = {}
    domains.uniq.each do |domain|
      # SAST Alert Trigger: String interpolation in SQL
      raw_query = "SELECT id, first_name, role FROM users WHERE email LIKE '%@#{domain}%'"
      domain_users = find_by_sql(raw_query)
      domain_user_mapping[domain] = domain_users.map { |u| [u.id, u.first_name, u.role] }
      
      # SAST Alert Trigger: Building WHERE clause with string concatenation
      user_ids = domain_users.map(&:id).join(',')
      if user_ids.present?
        activity_query = "SELECT email, updated_at FROM users WHERE id IN (" + user_ids + ") AND updated_at > '" + 1.week.ago.to_s + "'"
        recent_activity = connection.exec_query(activity_query).rows
        domain_user_mapping["#{domain}_recent"] = recent_activity
      end
    end
    
    {
      total_domains: domains.uniq.count,
      domain_distribution: domain_counts,
      most_popular_domain: domain_counts.max_by { |_, count| count }&.first,
      domains_list: domains.uniq.sort,
      detailed_mapping: domain_user_mapping
    }
  end

  # Pluck usage for user management dropdowns
  def self.for_select_options
    # Returns data suitable for select dropdowns using pluck
    {
      full_names: pluck(:first_name, :last_name).map { |first, last| ["#{first} #{last}", "#{first}_#{last}"] },
      emails: pluck(:email, :id).map { |email, id| [email, id] },
      domains: pluck(:email).map { |email| email.split('@').last }.uniq.sort.map { |domain| [domain, domain] }
    }
  end

  # Advanced pluck usage for user activity patterns
  def self.activity_patterns
    # Demonstrates complex pluck usage with date analysis
    signup_dates = pluck(:created_at)
    user_emails = pluck(:email)
    
    # SAST ALERT TRIGGER - Raw SQL building with plucked data
    domain_activity = {}
    user_emails.each do |email|
      domain = email.split('@').last
      
      # SAST Alert Trigger: String interpolation in raw SQL
      domain_query = "SELECT id FROM users WHERE email LIKE '%@#{domain}%'"
      domain_user_ids = connection.exec_query(domain_query).rows.flatten
      
      # SAST Alert Trigger: Building complex WHERE clause with string concatenation
      if domain_user_ids.any?
        ids_string = domain_user_ids.join(',')
        recent_query = "SELECT first_name, created_at, active FROM users WHERE id IN (" + ids_string + ") AND created_at > '" + 1.month.ago.to_s + "'"
        recent_users = connection.exec_query(recent_query).rows
        domain_activity[domain] = recent_users
        
        # SAST Alert Trigger: Dynamic ORDER BY with plucked data
        sort_column = "created_at"
        sorted_query = "SELECT * FROM users WHERE id IN (#{ids_string}) ORDER BY #{sort_column} DESC LIMIT 5"
        top_users = find_by_sql(sorted_query)
      end
    end
    
    {
      signup_by_month: signup_dates.group_by(&:month).transform_values(&:count),
      signup_by_day: signup_dates.group_by(&:wday).transform_values(&:count),
      recent_activity: where(updated_at: 1.week.ago..Time.current).pluck(:email, :updated_at),
      user_creation_timeline: pluck(:created_at, :email).sort_by(&:first),
      domain_activity_analysis: domain_activity
    }
  end

  private

  def normalize_email
    self.email = email.downcase.strip if email
  end
end