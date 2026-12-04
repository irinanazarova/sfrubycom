class StartupsController < ApplicationController
  def index
    @startups = Company.startups.demos_first.with_attached_startup_logo
  end
end
