module Archive
  class SocialLinkPreview < ApplicationViewComponentPreview
    layout "lookbook/archive_preview"
    self.default_preview_template = "archive/social_link_preview/default"

    # @!group States
    def every_brand = render_with(links: Person::SocialLink.parse(%w[x.com/palkan_tula linkedin.com/in/palkan bsky.app/profile/palkan
      youtube.com/@evilmartians palkan.substack.com github.com/palkan]))

    def personal_site = render_with(links: Person::SocialLink.parse(["paolino.me"]))
    # @!endgroup
  end
end
