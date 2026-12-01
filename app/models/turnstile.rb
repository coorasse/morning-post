require "net/http"

class Turnstile
  def self.enabled?
    Rails.configuration.x.turnstile_secret_key.present?
  end

  VERIFY_URL = URI("https://challenges.cloudflare.com/turnstile/v0/siteverify")

  def self.verify(token, remote_ip)
    return true unless enabled?
    return false if token.blank?

    response = Net::HTTP.post_form(VERIFY_URL, secret: Rails.configuration.x.turnstile_secret_key, response: token,
                                               remoteip: remote_ip)
    response.is_a?(Net::HTTPSuccess) && JSON.parse(response.body)["success"] == true
  rescue JSON::ParserError, SocketError, SystemCallError, Timeout::Error
    false
  end
end
