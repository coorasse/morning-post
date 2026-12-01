class AddConfirmationSentAtToSubscribers < ActiveRecord::Migration[8.1]
  def change
    add_column :subscribers, :confirmation_sent_at, :datetime
  end
end
