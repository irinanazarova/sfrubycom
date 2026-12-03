module Mailers
  class UserMailerPreview < ApplicationMailerPreview
    # @param name "User's name"
    # @param token text
    def magic_link(name: "Alice", token: "secret_token")
      render_email(UserMailer.with(user: build_user(name:)).magic_link(token))
    end

    # @param email "Invited email"
    # @param token text
    def invitation(email: "invited@example.com", token: "secret_token")
      render_email(UserMailer.with(email:).invitation(token))
    end
  end
end
