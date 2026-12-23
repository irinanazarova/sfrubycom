class Recruiting::RegistrationRequestsController < ApplicationController
  rate_limit to: 10, within: 1.hour, by: -> { params[:invitation_code] }, with: -> { redirect_to invitation_path(params[:invitation_code]), alert: t("recruiting.registration_requests.too_many") }

  def create
    @invitation = Invitation.recruiter.open.find_by!(code: params[:invitation_code])
    @registration_request_form = Recruiting::RegistrationRequestForm.new(invitation: @invitation, **params.expect(recruiting_registration_request: [:email]))

    if @registration_request_form.save
      redirect_to invitation_path(@invitation.code), status: :see_other, notice: t(".sent", email: @registration_request_form.email)
    else
      render "invitations/recruiter", status: :unprocessable_content
    end
  end
end
