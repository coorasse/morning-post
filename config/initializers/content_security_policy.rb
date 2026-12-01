# Be sure to restart your server when you modify this file.

Rails.application.configure do
  config.content_security_policy do |policy|
    turnstile = "https://challenges.cloudflare.com"

    policy.default_src :none
    policy.style_src :self
    policy.img_src :self
    policy.script_src turnstile
    policy.frame_src turnstile
    policy.form_action :self
    policy.base_uri :none
    policy.frame_ancestors :none
  end
end
