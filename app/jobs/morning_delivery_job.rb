class MorningDeliveryJob < ApplicationJob
  def perform
    Post.import(Feed.fetch)

    posts = Post.undelivered.to_a
    return if posts.empty?

    Subscriber.confirmed.find_each do |subscriber|
      SubscriberMailer.with(subscriber:, posts:).digest.deliver_later
    end
    Post.where(id: posts).update_all(delivered_at: Time.current)
  end
end
