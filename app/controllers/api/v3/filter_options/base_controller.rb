# frozen_string_literal: true

class API::V3::FilterOptions::BaseController < API::FilterOptions::BaseController
  before_action :skip_authorization
end