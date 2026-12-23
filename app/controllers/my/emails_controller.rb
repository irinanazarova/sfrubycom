class My::EmailsController < My::BaseController
  include EmailLimited

  limit_emails to: -> { requested_email }, only: :create, with: -> { redirect_to my_profile_path, alert: t("my.emails.create.too_many") }

  def create
    address = current_user.emails.find_or_initialize_by(email: requested_email)
    saved = address.save
    return redirect_to(my_profile_path, status: :see_other, alert: address.errors.full_messages.to_sentence) unless saved || address.errors.of_kind?(:email, :taken)

    return redirect_to(my_profile_path, status: :see_other, notice: t(".already_confirmed", email: address.email)) if address.confirmed?

    UserMailer.with(address:).email_confirmation.deliver_later if saved
    redirect_to my_profile_path, status: :see_other, notice: t(".sent", email: address.email)
  end

  def destroy
    current_user.emails.find(params[:id]).destroy!
    redirect_to my_profile_path, status: :see_other, notice: t(".removed")
  end

  private

  def requested_email = params.expect(user_email: [:email])[:email]
end
