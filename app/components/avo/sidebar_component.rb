class Avo::SidebarComponent < Avo::BaseComponent
  include Avo::Concerns::PrivateAccess

  ToDo = Data.define(:name, :count, :path, :icon)

  prop :sidebar_open, default: false
  prop :for_mobile, default: false

  def to_dos
    @to_dos ||= [
      ToDo.new(name: "Jobs to review", count: ::Job.pending_review.count, icon: "briefcase",
        path: helpers.avo.resources_jobs_path(**Avo::Resources::Job::StatusFilter.link_params("pending_review"))),
      ToDo.new(name: "Introductions to pass on", count: ::Introduction.requested.count, icon: "users-plus",
        path: helpers.avo.resources_introductions_path(**Avo::Resources::Introduction::StatusFilter.link_params("requested"))),
      ToDo.new(name: "Unread feedback", count: ::Feedback.unread.count, icon: "message-circle",
        path: helpers.avo.resources_feedbacks_path(**Avo::Resources::Feedback::ReadFilter.link_params("unread")))
    ].select { it.count.positive? }
  end

  def on_to_do? = to_dos.any? { on?(it) }

  def on?(to_do)
    path, query = to_do.path.split("?")
    request.path == path && Rack::Utils.parse_query(query) <= request.query_parameters
  end

  def with_current_page?(group) = group.items.any? { current?(it) }

  def fold_data(group)
    return {} if with_current_page?(group)

    {controller: "menu", menu_target: "self", menu_key_param: "admin_menu.#{group.key}", menu_default_collapsed_state: group.folded ? "collapsed" : "expanded"}
  end

  def folded?(group) = group.folded && !with_current_page?(group)

  def resources_by_key = @resources_by_key ||= Avo.resource_manager.resources_for_navigation(helpers._current_user).index_by(&:route_key)

  def stimulus_target = @for_mobile ? "mobileSidebar" : "sidebar"

  private

  def current?(item)
    resource = resources_by_key[item] or return false

    "#{request.path}/".start_with?("#{helpers.resources_path(resource:)}/")
  end
end
