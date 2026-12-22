class My::BaseController < ApplicationController
  before_action :authenticate!
end
