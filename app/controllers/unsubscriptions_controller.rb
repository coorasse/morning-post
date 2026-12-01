class UnsubscriptionsController < ApplicationController
  include SubscriberToken

  # Mail clients perform RFC 8058 one-click unsubscribes without a CSRF token.
  skip_forgery_protection only: :create
  before_action -> { find_subscriber_by_token(:unsubscription) }

  def show
  end

  def create
    @subscriber.destroy!
    redirect_to root_path, notice: t("unsubscriptions.create.success")
  end
end
