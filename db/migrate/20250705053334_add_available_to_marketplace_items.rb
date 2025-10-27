class AddAvailableToMarketplaceItems < ActiveRecord::Migration[7.1]
  def change
    add_column :marketplace_items, :available, :boolean
  end
end
