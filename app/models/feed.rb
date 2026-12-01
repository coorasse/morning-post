require "net/http"

class Feed
  class FetchError < StandardError; end

  def self.fetch(url = Rails.configuration.x.feed_url)
    response = Net::HTTP.get_response(URI(url))
    raise FetchError, "#{url} responded with #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    Feedjira.parse(response.body)
  end
end
