class InvitationsController < ApplicationController
  def show
    @invitation = Invitation.open.find_by(code: params[:code])
    return render(:closed, status: :gone) unless @invitation

    if @invitation.recruiter?
      @registration_request_form = Recruiting::RegistrationRequestForm.new(invitation: @invitation)
      return render(:recruiter)
    end

    session[:invitation_code] = @invitation.code
    session[:redirect_on_auth] = my_profile_path
  end
end
