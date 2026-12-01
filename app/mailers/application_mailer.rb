class ApplicationMailer < ActionMailer::Base
  default from: -> { ENV.fetch("MAIL_FROM", "morning-post@example.com") }
  layout "mailer"
end
