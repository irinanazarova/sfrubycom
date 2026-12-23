module My
  module Profiles
    class EmailsPreview < ApplicationViewComponentPreview
      # @!group States
      def one_address = render_with(user: build_user, emails: [])

      def extra_addresses
        render_with(user: build_user, emails: [
          User::Email.new(id: 1, email: "alice@work.example.com", confirmed_at: Time.zone.local(2026, 12, 1)),
          User::Email.new(id: 2, email: "alice@old.example.com")
        ])
      end
      # @!endgroup
    end
  end
end
