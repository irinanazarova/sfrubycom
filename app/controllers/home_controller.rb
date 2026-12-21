class HomeController < ApplicationController
  def show
    @conference = Conference.upcoming

    respond_to do |format|
      format.html
      format.md { @upcoming_events = Event.not_over.to_a }
    end
  end
end
