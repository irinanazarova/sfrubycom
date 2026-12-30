require "rails_helper"

describe "/recruiting/registration" do
  let(:invitation) { create(:invitation, :for_recruiter) }
  let(:email) { "sam@#{invitation.company.domains.first.domain}" }
  let(:token) { Auth::WorkAddressToken.generate(invitation:, email:) }

  describe "GET /join/:code" do
    let(:request) { get "/join/#{invitation.code}" }

    it { is_expected.to have_http_status(:ok) }
  end

  describe "POST /join/:code/registration_request" do
    let(:form_params) { {email:} }
    let(:request) { post "/join/#{invitation.code}/registration_request", params: {recruiting_registration_request: form_params} }

    it "sends the link to the work address" do
      expect { request }.to have_enqueued_mail(RecruiterMailer, :join).with(params: {invitation:, email:}, args: [])
    end

    it "sends nothing to an address elsewhere" do
      form_params[:email] = "sam@elsewhere.example"

      expect { request }.not_to have_enqueued_mail
      is_expected.to have_http_status(:unprocessable_content)
    end

    [",", ";", " ", "\n"].each do |separator|
      it "refuses a list of addresses joined by #{separator.inspect}, since the mail would go to all of them" do
        form_params[:email] = "stranger@elsewhere.example#{separator}#{email}"

        expect { request }.not_to have_enqueued_mail
        is_expected.to have_http_status(:unprocessable_content)
      end
    end

    context "with an invitation of an engineer" do
      let(:invitation) { create(:invitation) }
      let(:email) { "sam@example.com" }

      it { is_expected.to have_http_status(:not_found) }
    end
  end

  describe "GET /new" do
    let(:request) { get "/recruiting/registration/new", params: {token:} }

    it "changes nothing, since mail scanners open links" do
      expect { request }.not_to change { [User.count, invitation.reload.accepted_at] }
      is_expected.to have_http_status(:ok)
    end

    context "with a revoked invitation" do
      before { invitation.revoke }

      it { is_expected.to have_http_status(:gone) }
    end

    context "with a damaged token" do
      let(:token) { "damaged" }

      it { is_expected.to have_http_status(:gone) }
    end
  end

  describe "POST /" do
    let(:form_params) { {name: "Sam"} }
    let(:request) { post "/recruiting/registration", params: {token:, recruiting_registration: form_params} }

    specify do
      expect { request }.to change(Recruiter, :count).by(1)
      is_expected.to redirect_to("/recruiting/candidates")
      expect(User.find_by(email:)).to be_recruiter
      expect(User.find_by(email:).recruiter).to be_active
    end

    it "shows the error of a name too long for an email" do
      form_params[:name] = "a" * (User::NAME_MAX_LENGTH + 1)

      expect { request }.not_to change(User, :count)
      is_expected.to have_http_status(:unprocessable_content)
    end

    it "works once" do
      token
      invitation.accept(user: create(:user), github_login: nil)

      expect { request }.not_to change(User, :count)
      is_expected.to have_http_status(:gone)
    end

    it "lets in the account that has the address" do
      engineer = create(:user_email, email:).user

      expect { request }.not_to change(User, :count)
      expect(engineer.reload.recruiter.company).to eq(invitation.company)
      expect(engineer).to be_engineer
    end
  end
end
