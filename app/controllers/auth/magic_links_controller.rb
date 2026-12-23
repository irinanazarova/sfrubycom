module Auth
  class MagicLinksController < ApplicationController
    MAX_LINKS_PER_HOUR = 60
    MAX_LINKS_PER_ADDRESS_PER_HOUR = 5

    rate_limit to: MAX_LINKS_PER_HOUR, within: 1.hour, only: :create, name: "visitor", with: -> { refuse_link }
    rate_limit to: MAX_LINKS_PER_ADDRESS_PER_HOUR, within: 1.hour, only: :create, name: "address", by: -> { magic_link_form.email }, with: -> { refuse_link }

    def create
      if magic_link_form.save
        render partial: "sent"
      else
        render partial: "form", locals: {form: magic_link_form}, status: :unprocessable_content
      end
    end

    def show
      user = MagicLink.authenticate(params[:id])

      return redirect_to auth_sign_in_path, alert: t(".invalid") unless user

      login_user!(user)
      redirect_to after_authentication_path, notice: t("auth.signed_in")
    end

    private

    def magic_link_form = @magic_link_form ||= RequestMagicLinkForm.from(params.expect(auth_magic_link: [:email]))

    def refuse_link
      magic_link_form.errors.add(:base, t("auth.magic_links.create.too_many"))
      render partial: "form", locals: {form: magic_link_form}, status: :too_many_requests
    end
  end
end
