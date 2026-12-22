class SitemapsController < ApplicationController
  def show
    @pages = SitePage.all
    @posts = Post.published.newest_first
    expires_in 1.hour, public: true
  end
end
