class Subscriber < ApplicationRecord
  normalizes :email, with: ->(email) { email.strip.downcase }

  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }

  scope :confirmed, -> { where.not(confirmed_at: nil) }
  scope :stale, -> { where(confirmed_at: nil, updated_at: ...30.days.ago) }

  generates_token_for :confirmation, expires_in: 2.days
  generates_token_for :unsubscription

  def confirmed?
    confirmed_at.present?
  end

  def confirm!
    update!(confirmed_at: Time.current) unless confirmed?
  end

  CONFIRMATION_RESEND_INTERVAL = 1.day

  def send_confirmation
    return if confirmed? || confirmation_sent_at&.after?(CONFIRMATION_RESEND_INTERVAL.ago)

    update!(confirmation_sent_at: Time.current)
    SubscriberMailer.with(subscriber: self).confirmation.deliver_later
  end
end
