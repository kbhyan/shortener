class CreateShortLinks < ActiveRecord::Migration[8.1]
  def change
    create_table :short_links do |t|
      t.string :original_url, null: false
      t.string :slug, null: false
      t.integer :clicks_count, null: false, default: 0
      t.datetime :expires_at
      t.datetime :last_clicked_at

      t.timestamps
    end

    add_index :short_links, :slug, unique: true
    add_index :short_links, :expires_at
  end
end
