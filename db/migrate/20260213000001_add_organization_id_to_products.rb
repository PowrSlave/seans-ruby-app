# Add organization_id to products for the JOIN operations
class AddOrganizationIdToProducts < ActiveRecord::Migration[7.0]
  def change
    unless column_exists?(:products, :organization_id)
      add_column :products, :organization_id, :integer
      add_index :products, :organization_id
    end
  end
end