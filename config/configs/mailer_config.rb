class MailerConfig < ApplicationConfig
  attr_config :reply_to, from: "advent@example.com"

  def to_default_options = {reply_to:, from:}.compact
end
