require "rails_helper"

RSpec.describe MorningDeliveryJob do
  before do
    stub_request(:get, Rails.configuration.x.feed_url).to_return(body: file_fixture("feed.xml").read)
    Post.create!(guid: "https://coorasse.com/blog/the-homework-machine", title: "The homework machine",
                 url: "https://coorasse.com/blog/the-homework-machine/", delivered_at: 1.month.ago)
  end

  it "sends new posts to confirmed subscribers only" do
    confirmed = Subscriber.create!(email: "reader@example.com", confirmed_at: 1.day.ago)
    Subscriber.create!(email: "pending@example.com")

    perform_enqueued_jobs { described_class.perform_now }

    expect(ActionMailer::Base.deliveries.map(&:to)).to eq([ [ confirmed.email ] ])
    expect(ActionMailer::Base.deliveries.last.subject).to eq("KidsOS")
    expect(Post.undelivered).to be_empty
  end

  it "sends nothing when there are no new posts" do
    Subscriber.create!(email: "reader@example.com", confirmed_at: 1.day.ago)
    described_class.perform_now

    expect { described_class.perform_now }.not_to have_enqueued_mail
  end
end
