class LookbookController < Lookbook::PreviewController
  class Current < ActiveSupport::CurrentAttributes
    attribute :user
  end

  helper_method :current_user

  # A group page renders each scenario with its own controller. Share Herb's region counter between them
  # (through the request), so that each rendered partial with client state gets its own region.
  before_action do
    instance_variable_set(Herb::Engine::Slots::Visitor::OCCURRENCES, request.env["herb.region_occurrences"] ||= Hash.new(0))
  end

  def prepend_application_view_paths
    super
    prepend_view_path(Rails.root.join("lookbook/app/views"))
  end

  def current_user
    Current.user
  end
end
