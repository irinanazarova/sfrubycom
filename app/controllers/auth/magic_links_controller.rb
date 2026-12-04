module Auth
  class MagicLinksController < ApplicationController
    def create
      @magic_link_form = RequestMagicLinkForm.from(params.require(:auth_magic_link))

      if @magic_link_form.save
        render partial: "sent"
      else
        render partial: "form", locals: {form: @magic_link_form}, status: :unprocessable_content
      end
    end

    def show
      user = MagicLink.authenticate(params[:id])

      return redirect_to auth_sign_in_path, alert: t(".invalid") unless user

      login_user!(user)
      redirect_to after_authentication_path, notice: t("auth.signed_in")
    end
  end
end
