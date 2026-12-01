class ConfirmationsController < ApplicationController
  include SubscriberToken

  before_action -> { find_subscriber_by_token(:confirmation) }

  def show
  end

  def create
    @subscriber.confirm!
    redirect_to root_path, notice: t("confirmations.create.success")
  end
end
