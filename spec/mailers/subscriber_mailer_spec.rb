require "rails_helper"

RSpec.describe SubscriberMailer do
  let(:subscriber) { Subscriber.create!(email: "reader@example.com", confirmed_at: 1.day.ago) }

  describe "#digest" do
    let(:posts) do
      [ Post.create!(guid: "1", title: "First", url: "https://example.com/first"),
        Post.create!(guid: "2", title: "Second", url: "https://example.com/second") ]
    end
    let(:mail) { described_class.with(subscriber:, posts:).digest }

    it "lists the posts and supports one-click unsubscribe" do
      expect(mail.subject).to eq("2 new posts on Morning Post")
      expect(mail.html_part.body.to_s).to include("https://example.com/first", "https://example.com/second")
      expect(mail["List-Unsubscribe"].value).to match(%r{<http://.+/unsubscription\?token=.+>})
      expect(mail["List-Unsubscribe-Post"].value).to eq("List-Unsubscribe=One-Click")
    end
  end
end
