class HomeController < ApplicationController
  def show
    @conference = Conference.upcoming
  end
end
