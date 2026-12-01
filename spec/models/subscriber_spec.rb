require "rails_helper"

RSpec.describe Subscriber do
  describe ".stale" do
    it "returns unconfirmed subscribers untouched for 30 days" do
      stale = described_class.create!(email: "stale@example.com", updated_at: 31.days.ago)
      described_class.create!(email: "recent@example.com", updated_at: 29.days.ago)
      described_class.create!(email: "confirmed@example.com", confirmed_at: 40.days.ago, updated_at: 40.days.ago)

      expect(described_class.stale).to contain_exactly(stale)
    end
  end

  describe "#send_confirmation" do
    let(:subscriber) { described_class.create!(email: "reader@example.com") }

    it "sends the confirmation email" do
      expect { subscriber.send_confirmation }.to have_enqueued_mail(SubscriberMailer, :confirmation)
    end

    it "does not send it again within a day" do
      subscriber.send_confirmation

      expect { subscriber.send_confirmation }.not_to have_enqueued_mail
    end

    it "sends it again after a day" do
      subscriber.send_confirmation
      travel 25.hours

      expect { subscriber.send_confirmation }.to have_enqueued_mail(SubscriberMailer, :confirmation)
    end
  end
end
