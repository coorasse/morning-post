require "rails_helper"

RSpec.describe SubscriptionsController do
  describe "#new" do
    it "shows the subscription form" do
      get new_subscription_path

      expect(response).to have_http_status(:ok)
    end
  end

  describe "#create" do
    it "creates a subscriber and sends the confirmation email" do
      expect { post subscriptions_path, params: { email: " Reader@Example.com " } }
        .to change(Subscriber, :count).by(1)
        .and have_enqueued_mail(SubscriberMailer, :confirmation)

      expect(Subscriber.last.email).to eq("reader@example.com")
      expect(response).to redirect_to(new_subscription_path)
    end

    it "does not send another confirmation to confirmed subscribers" do
      Subscriber.create!(email: "reader@example.com", confirmed_at: 1.day.ago)

      expect { post subscriptions_path, params: { email: "reader@example.com" } }.not_to have_enqueued_mail
    end

    it "does not send the confirmation twice in a row" do
      post subscriptions_path, params: { email: "reader@example.com" }

      expect { post subscriptions_path, params: { email: "reader@example.com" } }.not_to have_enqueued_mail
    end

    it "rejects the subscription when the Turnstile check fails" do
      Rails.configuration.x.turnstile_secret_key = "secret"

      expect { post subscriptions_path, params: { email: "reader@example.com" } }.not_to change(Subscriber, :count)
      expect(flash[:alert]).to eq("We could not check that you are a person. Please try again.")
    ensure
      Rails.configuration.x.turnstile_secret_key = nil
    end

    it "ignores bots filling in the honeypot" do
      expect { post subscriptions_path, params: { email: "bot@example.com", website: "spam" } }
        .not_to change(Subscriber, :count)
    end

    it "rejects invalid emails" do
      post subscriptions_path, params: { email: "not-an-email" }

      expect(flash[:alert]).to eq("Please enter a valid email address.")
    end
  end
end
