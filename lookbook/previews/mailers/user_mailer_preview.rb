module Mailers
  class UserMailerPreview < ApplicationMailerPreview
    # @param name "User's name"
    # @param token text
    def magic_link(name: "Alice", token: "secret_token")
      render_email(UserMailer.with(user: build_user(name:), email: "alice@example.com").magic_link(token))
    end

    def email_confirmation
      render_email(UserMailer.with(address: User::Email.new(id: 1, email: "alice@work.example.com")).email_confirmation)
    end

    # @param email "Address of the new member"
    # @param token text
    def registration(email: "ada@example.com", token: "secret_token")
      render_email(UserMailer.with(email:).registration(token))
    end

    # @param email "Invited email"
    # @param token text
    def invitation(email: "invited@example.com", token: "secret_token")
      render_email(UserMailer.with(email:).invitation(token))
    end
  end
end
