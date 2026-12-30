require "net/smtp"

class MailDeliveryJob < ActionMailer::MailDeliveryJob
  NOTHING_SENT_ERRORS = [Net::OpenTimeout, Net::SMTPServerBusy, Errno::ECONNREFUSED, SocketError].freeze

  self.log_arguments = false

  discard_on ActiveJob::DeserializationError::RecordNotFound
  retry_on(*NOTHING_SENT_ERRORS, wait: :polynomially_longer, attempts: 5)
end
