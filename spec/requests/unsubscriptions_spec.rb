require "rails_helper"

RSpec.describe UnsubscriptionsController do
  let!(:subscriber) { Subscriber.create!(email: "reader@example.com", confirmed_at: 1.day.ago) }
  let(:token) { subscriber.generate_token_for(:unsubscription) }

  describe "#show" do
    it "asks to confirm the unsubscription" do
      get unsubscription_path(token:)

      expect(response.body).to include("reader@example.com")
    end
  end

  describe "#create" do
    it "deletes the subscriber on a one-click unsubscribe" do
      expect { post unsubscription_path(token:), params: { "List-Unsubscribe" => "One-Click" } }
        .to change(Subscriber, :count).by(-1)
    end
  end
end
