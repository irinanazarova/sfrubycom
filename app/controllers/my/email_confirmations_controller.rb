class My::EmailConfirmationsController < My::BaseController
  before_action :set_address

  def show
  end

  def update
    if @address.confirm
      redirect_to my_profile_path, status: :see_other, notice: t(".confirmed", email: @address.email)
    else
      redirect_to my_profile_path, status: :see_other, alert: @address.errors.full_messages.to_sentence
    end
  end

  private

  def set_address
    @address = current_user.emails.find_by_token_for(:confirmation, params[:token])
    redirect_to my_profile_path, alert: t("my.email_confirmations.invalid") unless @address
  end
end
