require "rails_helper"

RSpec.describe Turnstile do
  describe ".verify" do
    it "accepts everything when no secret key is configured" do
      expect(described_class.verify(nil, "127.0.0.1")).to be(true)
    end

    context "with a secret key" do
      before { Rails.configuration.x.turnstile_secret_key = "secret" }
      after { Rails.configuration.x.turnstile_secret_key = nil }

      it "rejects a missing token without calling Cloudflare" do
        expect(described_class.verify("", "127.0.0.1")).to be(false)
      end

      it "accepts a token confirmed by Cloudflare" do
        stub_request(:post, described_class::VERIFY_URL)
          .with(body: { secret: "secret", response: "token", remoteip: "127.0.0.1" })
          .to_return(body: { success: true }.to_json)

        expect(described_class.verify("token", "127.0.0.1")).to be(true)
      end

      it "rejects a token refused by Cloudflare" do
        stub_request(:post, described_class::VERIFY_URL).to_return(body: { success: false }.to_json)

        expect(described_class.verify("token", "127.0.0.1")).to be(false)
      end

      it "rejects the token when Cloudflare cannot be reached" do
        stub_request(:post, described_class::VERIFY_URL).to_timeout

        expect(described_class.verify("token", "127.0.0.1")).to be(false)
      end
    end
  end
end
