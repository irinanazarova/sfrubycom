module Recruiting
  module RegistrationRequests
    class FormPreview < ApplicationViewComponentPreview
      # @!group States
      def blank = render_with(form: Recruiting::RegistrationRequestForm.new(invitation:), invitation:)

      def with_an_address_elsewhere = render_with(form: Recruiting::RegistrationRequestForm.new(invitation:, email: "sam@gmail.com").tap(&:validate), invitation:)
      # @!endgroup

      private

      def invitation = @invitation ||= Invitation.new(code: "code", name: "Sam", audience: "recruiter", company: Company.new(name: "Gusto"))
    end
  end
end
