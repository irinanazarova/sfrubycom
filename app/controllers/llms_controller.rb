class LlmsController < ApplicationController
  def show
    @conference = Conference.upcoming
    @twins = SitePage.twinned
    expires_in 1.hour, public: true
  end

  def full
    @markdown_by_twin = SitePage.twinned.index_with { render_twin(it) }.compact
    expires_in 1.hour, public: true
  end

  private

  def render_twin(page)
    Rails.error.handle(fallback: -> {}) do
      status, _headers, body = Rails.application.routes.call(twin_request_env(page))
      raise ActionController::RoutingError, "#{page.markdown_path} answered #{status}" unless status == Rack::Utils.status_code(:ok)

      read_body(body)
    ensure
      body.try(:close)
    end
  end

  def twin_request_env(page)
    Rack::MockRequest.env_for(page.markdown_path, "HTTP_HOST" => request.host).merge(Rails.application.env_config)
  end

  def read_body(body) = [].tap { |chunks| body.each { chunks << it } }.join
end
