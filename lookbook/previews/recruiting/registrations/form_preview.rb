module Recruiting
  module Registrations
    class FormPreview < ApplicationViewComponentPreview
      def default = render_with(form: Recruiting::RegistrationForm.new(email: "sam@example.com", name: "Sam"), token: "token")
    end
  end
end
