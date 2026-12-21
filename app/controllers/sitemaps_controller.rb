class SitemapsController < ApplicationController
  def show
    @pages = SitePage.all
    expires_in 1.hour, public: true
  end
end
