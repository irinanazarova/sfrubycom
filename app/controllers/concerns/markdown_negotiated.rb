module MarkdownNegotiated
  extend ActiveSupport::Concern

  MARKDOWN = "text/markdown"
  HTML = "text/html"
  RANGES_MATCHING_HTML = [HTML, "text/*", "*/*"].freeze

  included do
    helper_method :markdown_twin_url
    before_action :negotiate_markdown, unless: :format_in_url?
    after_action :link_markdown_twin
    rescue_from ActionController::UnknownFormat, with: :render_markdown_not_found
  end

  private

  def markdown_twin_url
    canonical_url(SitePage.markdown_path(request.path)) if markdown_twin?
  end

  def markdown_twin? = SitePage.twinned.any? { it.path == SitePage.html_path(request.path) }

  def format_in_url? = params[:format].present?

  def negotiate_markdown
    request.format = markdown_twin? ? :md : :html if markdown_preferred?
  end

  def markdown_preferred?
    qualities = accepted_qualities
    markdown_quality = qualities.fetch(MARKDOWN, 0)
    markdown_quality.positive? && markdown_quality >= html_quality(qualities)
  end

  def html_quality(qualities) = qualities.values_at(*RANGES_MATCHING_HTML).compact.first || 0

  def accepted_qualities
    request.headers["Accept"].to_s.split(",").to_h do |media_range|
      type, *parameters = media_range.split(";").map { it.strip.downcase }
      quality = parameters.find { it.start_with?("q=") }
      [type, quality ? quality.delete_prefix("q=").to_f : 1.0]
    end
  end

  def link_markdown_twin
    return unless response.successful? && markdown_twin?

    append_header("vary", "Accept")
    case response.media_type
    when MARKDOWN
      response.headers["link"] = %(<#{canonical_url}>; rel="canonical", <#{canonical_url}>; rel="alternate"; type="#{HTML}")
    when HTML
      append_header("link", %(<#{markdown_twin_url}>; rel="alternate"; type="#{MARKDOWN}"))
    end
  end

  def append_header(name, value)
    response.headers[name] = [response.headers[name], value].compact_blank.join(", ")
  end

  def render_markdown_not_found(exception)
    raise exception unless request.format.md?

    render "errors/not_found", formats: :md, status: :not_found
  end
end
