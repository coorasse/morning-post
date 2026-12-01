class SubscriptionsController < ApplicationController
  skip_forgery_protection only: :create
  rate_limit to: 10, within: 1.hour, only: :create

  def new
  end

  def create
    return redirect_to(new_subscription_path, notice: t("subscriptions.create.success")) if params[:website].present?

    subscriber = Subscriber.find_or_initialize_by(email: params.expect(:email))
    if subscriber.confirmed? || subscriber.save
      SubscriberMailer.with(subscriber:).confirmation.deliver_later unless subscriber.confirmed?
      redirect_to new_subscription_path, notice: t("subscriptions.create.success")
    else
      redirect_to new_subscription_path, alert: t("subscriptions.create.invalid")
    end
  end
end
