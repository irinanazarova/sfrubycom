class StartupsController < ApplicationController
  def index
    @startups = Company.ruby_products.demos_first.with_attached_logo
  end
end
