# frozen_string_literal: true

class Client < ActiveRecord::Base
  establish_connection :primary
  
  # Minimal client model for the flagging pattern
  validates :organization_id, presence: true
  
  scope :active, -> { where(active: true) }
end