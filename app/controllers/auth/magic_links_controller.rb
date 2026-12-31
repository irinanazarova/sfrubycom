module Auth
  class MagicLinksController < ApplicationController
    include EmailLimited

    limit_emails to: -> { magic_link_form.email }, with: -> { refuse_link }, only: :create, if: -> { magic_link_form.valid? }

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

      return_path = MagicLink.return_path(params[:id])
      return_after_auth_to(return_path) if return_path
      login_user!(user)
      redirect_to after_authentication_path, notice: t("auth.signed_in")
    end

    private

    def magic_link_form = @magic_link_form ||= RequestMagicLinkForm.new(**params.expect(auth_magic_link: [:email]), return_path: session[:redirect_on_auth])

    def refuse_link
      magic_link_form.errors.add(:base, t("auth.magic_links.create.too_many"))
      render partial: "form", locals: {form: magic_link_form}, status: :too_many_requests
    end
  end
end
