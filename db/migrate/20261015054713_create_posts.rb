class CreatePosts < ActiveRecord::Migration[8.1]
  def change
    create_table :posts do |t|
      t.string :guid, null: false
      t.string :title, null: false
      t.string :url, null: false
      t.text :summary
      t.datetime :published_at
      t.datetime :delivered_at

      t.timestamps
    end
    add_index :posts, :guid, unique: true
  end
end
