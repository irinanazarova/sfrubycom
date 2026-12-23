module JobAlerts
  class OfferPreview < ApplicationViewComponentPreview
    # @!group States
    def with_filters = render_with(filters: {"worktype" => "remote", "salary" => "150", "q" => "hotwire"}, alert: nil)

    def without_filters = render_with(filters: {}, alert: nil)

    def with_an_alert = render_with(filters: {}, alert: JobAlert.new)
    # @!endgroup
  end
end
