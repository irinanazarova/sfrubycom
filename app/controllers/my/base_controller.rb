class My::BaseController < ApplicationController
  include VisitCounted

  before_action :authenticate!
end
