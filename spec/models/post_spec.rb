require "rails_helper"

RSpec.describe Post do
  describe ".import" do
    let(:feed) { Feedjira.parse(file_fixture("feed.xml").read) }

    it "marks the existing archive as delivered on the first import" do
      described_class.import(feed)

      expect(described_class.count).to eq(2)
      expect(described_class.undelivered).to be_empty
    end

    it "keeps new posts undelivered once posts exist" do
      described_class.create!(guid: "https://coorasse.com/blog/the-homework-machine", title: "The homework machine",
                              url: "https://coorasse.com/blog/the-homework-machine/", delivered_at: 1.month.ago)

      described_class.import(feed)

      post = described_class.undelivered.sole
      expect(post).to have_attributes(title: "KidsOS", url: "https://coorasse.com/blog/kidsos/",
                                      summary: "An operating system for kids.")
    end

    it "skips posts published in the future" do
      travel_to Time.zone.parse("2026-10-01")

      described_class.import(feed)

      expect(described_class.pluck(:title)).to eq([ "The homework machine" ])
    end
  end
end
