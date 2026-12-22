class LookbookController < Lookbook::PreviewController
  include StarsRepositories

  class Current < ActiveSupport::CurrentAttributes
    attribute :user
  end

  helper_method :current_user

  before_action :share_herb_regions_across_group_scenarios

  def prepend_application_view_paths
    super
    prepend_view_path(Rails.root.join("lookbook/app/views"))
  end

  def current_user
    Current.user
  end

  private

  def share_herb_regions_across_group_scenarios
    instance_variable_set(Herb::Engine::Slots::Visitor::OCCURRENCES, request.env["herb.region_occurrences"] ||= Hash.new(0))
  end
end
