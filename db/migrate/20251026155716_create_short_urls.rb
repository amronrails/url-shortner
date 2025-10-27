class CreateShortUrls < ActiveRecord::Migration[8.1]
  def change
    create_table :short_urls do |t|
      t.string :original_url, null: false
      t.string :short_code

      t.timestamps
    end
    add_index :short_urls, :short_code, unique: true
    add_index :short_urls, :original_url, unique: true
  end
end
