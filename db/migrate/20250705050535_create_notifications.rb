class CreateNotifications < ActiveRecord::Migration[7.1]
  def change
    create_table :notifications do |t|
      t.string :title
      t.text :message
      t.string :notification_type
      t.boolean :read
      t.datetime :read_at
      t.text :data
      t.references :user, null: false, foreign_key: true

      t.timestamps
    end
  end
end
