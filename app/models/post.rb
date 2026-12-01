class Post < ApplicationRecord
  validates :guid, presence: true, uniqueness: true
  validates :title, :url, presence: true

  scope :undelivered, -> { where(delivered_at: nil).order(:published_at) }

  # On the very first import the existing archive is marked as delivered, so subscribers only get new posts.
  def self.import(feed)
    delivered_at = Time.current unless exists?

    feed.entries.each do |entry|
      next if entry.published&.future?

      find_or_create_by!(guid: entry.entry_id || entry.url) do |post|
        post.title = entry.title
        post.url = entry.url
        post.summary = ActionController::Base.helpers.strip_tags(entry.summary.to_s).squish.truncate(400)
        post.published_at = entry.published
        post.delivered_at = delivered_at
      end
    end
  end
end
