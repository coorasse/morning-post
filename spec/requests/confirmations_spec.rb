require "rails_helper"

RSpec.describe ConfirmationsController do
  let(:subscriber) { Subscriber.create!(email: "reader@example.com") }
  let(:token) { subscriber.generate_token_for(:confirmation) }

  describe "#show" do
    it "asks to confirm the subscription" do
      get confirmation_path(token:)

      expect(response.body).to include("reader@example.com")
    end

    it "redirects with an invalid token" do
      get confirmation_path(token: "invalid")

      expect(response).to redirect_to(root_path)
    end
  end

  describe "#create" do
    it "confirms the subscriber" do
      post confirmation_path(token:)

      expect(subscriber.reload).to be_confirmed
    end

    it "rejects expired tokens" do
      token
      travel 3.days

      post confirmation_path(token:)

      expect(subscriber.reload).not_to be_confirmed
    end
  end
end
