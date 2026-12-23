module Mailers
  class ProductReviewMailerPreview < ApplicationMailerPreview
    def weekly = render_email(ProductReviewMailer.with(user: build_user).weekly)
  end
end
