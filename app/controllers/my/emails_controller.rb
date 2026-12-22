class My::EmailsController < My::BaseController
  rate_limit to: 10, within: 1.hour, only: :create, by: -> { current_user&.id }, with: -> { redirect_to my_profile_path, alert: t("my.emails.create.too_many") }

  def create
    address = current_user.emails.find_or_initialize_by(email: params.expect(user_email: [:email])[:email])
    return redirect_to(my_profile_path, status: :see_other, alert: address.errors.full_messages.to_sentence) unless address.save

    return redirect_to(my_profile_path, status: :see_other, notice: t(".already_confirmed", email: address.email)) if address.confirmed?

    UserMailer.with(address:).email_confirmation.deliver_later
    redirect_to my_profile_path, status: :see_other, notice: t(".sent", email: address.email)
  end

  def destroy
    current_user.emails.find(params[:id]).destroy!
    redirect_to my_profile_path, status: :see_other, notice: t(".removed")
  end
end
