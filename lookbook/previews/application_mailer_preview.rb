# @hidden
class ApplicationMailerPreview < ApplicationViewComponentPreview
  self.abstract_class = true

  layout "lookbook/mailer_preview"

  def render_email(email)
    render_with_template(
      locals: {email:},
      template: "layouts/lookbook/mailer_example_preview"
    )
  end
end
