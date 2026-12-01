class SubscriptionsController < ApplicationController
  skip_forgery_protection only: :create
  rate_limit to: 10, within: 1.hour, only: :create
  before_action :verify_turnstile, only: :create

  def new
  end

  def create
    return redirect_to(new_subscription_path, notice: t("subscriptions.create.success")) if params[:website].present?

    subscriber = Subscriber.find_or_initialize_by(email: params.expect(:email))
    if subscriber.confirmed? || subscriber.save
      subscriber.send_confirmation
      redirect_to new_subscription_path, notice: t("subscriptions.create.success")
    else
      redirect_to new_subscription_path, alert: t("subscriptions.create.invalid")
    end
  end

  private

  def verify_turnstile
    return if Turnstile.verify(params["cf-turnstile-response"], request.remote_ip)

    redirect_to new_subscription_path, alert: t("subscriptions.create.challenge_failed")
  end
end
