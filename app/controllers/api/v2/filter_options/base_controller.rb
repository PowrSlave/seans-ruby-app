# frozen_string_literal: true

class API::v2::FilterOptions::BaseController < API::FilterOptions::BaseController
  before_action :skip_authorization
end