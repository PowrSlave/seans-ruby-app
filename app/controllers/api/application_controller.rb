# frozen_string_literal: true

module API
  class ApplicationController < ActionController::API
    if Rails.env.development? && ENV["DISABLE_N_PLUS_ONE_DETECTION"].blank?
      around_action :n_plus_one_detection

      def n_plus_one_detection
        Prosopite.scan
        yield
      ensure
        Prosopite.finish
      end
    end

    around_action :track_cached_queries_by_sql

    include Auth::AuthenticateByToken
    include Pagy::Backend
    include Auth::Source
    include CollaboratorActivityTracking
    include Pundit::Authorization
    include CollaboratorRequestorNotification
    include API::ErrorHandling
    include API::EmailConfiguration
    include CurrentUserActivityLog

    devise_token_auth_group :member, contains: [:user, :api_investment_entity_collaborator]

    before_action :set_paper_trail_whodunnit
    before_action :log_investment_entity_collaborator_activity, if: -> { current_member.is_a?(InvestmentEntityCollaborator) }
    before_action :set_sentry_scope
    before_action do
      Current.white_label_organization_id = GetWhiteLabelOrganizationFromUrl.new(request.headers["HTTP_ORIGIN"]).call
    end
    before_action do
      Current.real_user_id = current_member&.id if current_member.is_a?(User)
    end
    after_action :set_min_client_version_header, :merge_pagy_headers
    after_action :notify_collaborator_requestor, if: -> { current_member.is_a?(InvestmentEntityCollaborator) }
    after_action :reset_features_list

    respond_to :json

    after_action :verify_authorized, except: :options

    def user_for_paper_trail
      current_member&.id
    end

    protected

    DEFAULT_LIMIT = 30
    MAX_ALLOWED_RECORD_LIMIT = 200

    def set_sentry_scope
      Sentry.set_user(id: current_member&.uid || current_user&.uid)
      Sentry.set_tags(organization_id: current_member&.organization&.uid || current_user&.organization&.uid)
    end

    def respond_with_invalid_cloud_storage_config_error(exception)
      SAF::Notifier::ErrorReporting.notify_exception(exception)
      respond_with_errors(base: I18n.t('errors.messages.invalid_cloud_storage'))
    end

    def respond_with_electronic_signature_error(exception)
      respond_with_errors(base: exception.base_error, detail: exception.detail)
    end

    def respond_with_contact_customer_support_error(exception)
      respond_with_errors(base: exception.message, status: :forbidden, fields: { error: 'IP' })
    end

    def render_json_data(data = {}, status = :ok)
      render json: { data: data }, status: status
    end

    def respond_with_errors(base: nil, fields: nil, status: :unprocessable_entity, detail: nil)
      # if respond_with_errors is called directly from controller action,
      # then we do not want :verify_authorized to raise an error if not yet authorized
      skip_authorization

      render json: { errors: { base: base, fields: fields, detail: detail } }, status: status
    end

    def respond_unauthorized(base: nil, fields: nil)
      render json: { errors: { base: base, fields: fields } }, status: :unauthorized
    end

    def respond_with_generic_error
      respond_with_errors(base: I18n.t(:generic_error), status: :unprocessable_entity)
    end

    def respond_with_not_found_error(resource_name)
      respond_with_errors(
        base: I18n.t(:not_found_error, resource_name: resource_name),
        status: :not_found
      )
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
        return [Pagy.new(count: 0), []]
      end

      records = records.uniq if distinct

      [pagyy, records]
    end

    def enforce_item_limit(item_count)
      [item_count.to_i, MAX_ALLOWED_RECORD_LIMIT].min
    end

    def set_min_client_version_header
      response.set_header('X-Min-Client-Version', SAF::Features.get_min_version_for(request_source))
    end

    def merge_pagy_headers
      pagy_headers_merge(@pagy) if @pagy
    end

    def resource_error(resource)
      resource.errors.full_messages.to_sentence
    end

    def respond_to_interactor(result:, message: nil, status: nil)
      if result.success?
        yield if block_given?
      else
        respond_with_errors(base: message || result.message, status: status || result.status, fields: result.fields)
      end
    end

    def preload_associations(records:, associations:)
      ActiveRecord::Associations::Preloader.new(
        records: records,
        associations: associations
      ).call
    end

    def preload_current_user_role_capabilities
      preload_associations(
        records: [current_user],
        associations: { role: :capabilities }
      )
    end

    def reset_features_list
      SAF::Features.reset_features_list
    end

    def track_cached_queries_by_sql
      unless ENV["TRACK_CACHED_QUERIES_BY_SQL"].to_s == "true"
        yield
        return
      end

      counter = CachedQueriesCounter.new
      subscriber = ActiveSupport::Notifications.subscribe('sql.active_record', counter)

      begin
        yield
      ensure
        ActiveSupport::Notifications.unsubscribe(subscriber)

        high_cached_queries = counter.high_cached_queries
        if high_cached_queries.any?
          SAF::Notifier::ErrorReporting.notify_warning(
            "High cached query stats",
            extra: { cached_queries: high_cached_queries, params: request.params }
          )
        end
      end
    end
  end
end
