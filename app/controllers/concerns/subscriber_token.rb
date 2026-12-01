module SubscriberToken
  extend ActiveSupport::Concern

  private

  def find_subscriber_by_token(purpose)
    @subscriber = Subscriber.find_by_token_for(purpose, params[:token])
    redirect_to root_path, alert: t("subscriber_token.invalid") unless @subscriber
  end
end
