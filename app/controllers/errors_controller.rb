class ErrorsController < ApplicationController
  skip_before_action :refuse_change

  def not_found
    render status: :not_found, formats: markdown_requested? ? :md : :html
  end

  private

  def markdown_requested? = markdown_preferred? || requested_path.end_with?(SitePage::MARKDOWN_EXTENSION)

  def requested_path = request.get_header("action_dispatch.original_path").to_s
end
