class SubscriberMailer < ApplicationMailer
  before_action { @subscriber = params[:subscriber] }

  def confirmation
    @url = confirmation_url(token: @subscriber.generate_token_for(:confirmation))
    mail to: @subscriber.email, subject: t("subscriber_mailer.confirmation.subject", site: Rails.configuration.x.site_name)
  end

  def digest
    @posts = params[:posts]
    @unsubscribe_url = unsubscription_url(token: @subscriber.generate_token_for(:unsubscription))
    headers["List-Unsubscribe"] = "<#{@unsubscribe_url}>"
    headers["List-Unsubscribe-Post"] = "List-Unsubscribe=One-Click"

    mail to: @subscriber.email, subject: digest_subject
  end

  private

  def digest_subject
    return @posts.first.title if @posts.one?

    t("subscriber_mailer.digest.subject", site: Rails.configuration.x.site_name, count: @posts.size)
  end
end
