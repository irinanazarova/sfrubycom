class Recruiting::RegistrationsController < ApplicationController
  before_action :set_invitation

  def new
    @registration_form = Recruiting::RegistrationForm.new(invitation: @invitation, email: @work_address_token.email, name: @invitation.name)
  end

  def create
    @registration_form = Recruiting::RegistrationForm.new(invitation: @invitation, email: @work_address_token.email, name: params.dig(:recruiting_registration, :name))

    if (user = @registration_form.save)
      login_user!(user)
      redirect_to recruiting_candidates_path, status: :see_other, notice: t(".welcome")
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def set_invitation
    @work_address_token = Auth::WorkAddressToken.lookup(params[:token])
    @invitation = @work_address_token && Invitation.recruiter.open.find_by(code: @work_address_token.invitation_code)
    render "invitations/closed", status: :gone unless @invitation
  end
end
