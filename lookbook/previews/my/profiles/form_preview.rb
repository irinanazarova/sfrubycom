module My
  module Profiles
    class FormPreview < ApplicationViewComponentPreview
      # @!group States
      def with_handle = render_with(profile: build_profile)

      def without_handle = render_with(profile: build_profile(handle: nil))

      def with_errors = render_with(profile: build_profile(linkedin_url: "https://example.com/ada").tap(&:validate))
      # @!endgroup
    end
  end
end
