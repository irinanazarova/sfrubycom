class Avo::SidebarComponent < Avo::BaseComponent
  include Avo::Concerns::PrivateAccess

  ToDo = Data.define(:name, :count, :path, :icon)

  prop :sidebar_open, default: false
  prop :for_mobile, default: false

  def to_dos
    [
      ToDo.new(name: "Jobs to review", count: ::Job.pending_review.count, path: filtered_path(Avo::Resources::Job::StatusFilter, "pending_review", :resources_jobs_path), icon: "briefcase"),
      ToDo.new(name: "Introductions to pass on", count: ::Introduction.requested.count, path: filtered_path(Avo::Resources::Introduction::StatusFilter, "requested", :resources_introductions_path), icon: "users-plus"),
      ToDo.new(name: "Unread feedback", count: ::Feedback.unread.count, path: helpers.main_app.product_review_path, icon: "message-circle")
    ].select { it.count.positive? }
  end

  def resources_by_key = @resources_by_key ||= Avo.resource_manager.resources_for_navigation(helpers._current_user).index_by(&:route_key)

  def stimulus_target = @for_mobile ? "mobileSidebar" : "sidebar"

  private

  def filtered_path(filter, value, route) = helpers.avo.public_send(route, encoded_filters: Avo::Filters::BaseFilter.encode_filters({filter.to_s => value}))
end
