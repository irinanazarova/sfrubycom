require "herb/engine/runtime/middleware"
require "herb/engine/scoped_style/visitor"
require "herb/engine/component_tags/visitor"

ReActionView.configure do |config|
  config.intercept_erb = true
  config.debug_mode = Rails.env.development?
  config.slots = true
  config.external_template_mode = :skip

  if Rails.env.test?
    silent_warnings = Module.new { def warn(...) = nil }
    Herb::Visitor::Experimental.prepend(silent_warnings)
  end

  config.engine.parser_options = {dot_notation_tags: true}
  config.engine.visitors.use(Herb::Engine::ComponentTags::Visitor.new)
  config.engine.visitors.use(Herb::Engine::ScopedStyle::Visitor.new(deliver: :hoist))
end

Rails.application.config.after_initialize do
  ReActionView.config.engine.visitors.use(HerbExt::RegionVisitor.new)
  ReActionView::Template::Handlers::Herb.prepend(HerbExt::SerialCompilation)
end

Rails.application.config.middleware.move_before ActionDispatch::ShowExceptions, Herb::Engine::Runtime::Middleware
