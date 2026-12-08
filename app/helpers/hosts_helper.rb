module HostsHelper
  SDK_TAG = "Ruby SDK"

  def host_tag_plate_class(profile)
    return "px-plate--ruby" if profile.ruby_tag?

    "px-plate--gold" unless profile.tag == SDK_TAG
  end
end
