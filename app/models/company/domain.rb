class Company::Domain < ApplicationRecord
  FORMAT = /\A[a-z0-9-]+(?:\.[a-z0-9-]+)+\z/
  PUBLIC_MAIL_DOMAINS = %w[gmail.com googlemail.com outlook.com hotmail.com live.com yahoo.com icloud.com me.com mac.com aol.com hey.com
    fastmail.com gmx.com gmx.net mail.com proton.me protonmail.com pm.me zoho.com yandex.com qq.com 163.com].freeze

  belongs_to :company

  normalizes :domain, with: -> { it.strip.downcase.delete_prefix("@") }

  validates :domain, format: {with: FORMAT}, uniqueness: true, exclusion: {in: PUBLIC_MAIL_DOMAINS}
end
