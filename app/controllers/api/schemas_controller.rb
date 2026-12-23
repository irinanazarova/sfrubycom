class Api::SchemasController < Api::BaseController
  def show
    render json: resource_actions.map { |resource_path, actions| resource_schema(resource_path, actions) }
  end

  private

  def resource_actions
    Rails.application.routes.routes
      .filter_map { |route| route.defaults.values_at(:controller, :action) if route.defaults[:controller]&.start_with?("api/") }
      .reject { |resource_path, _| resource_path == controller_path }
      .group_by(&:first)
      .transform_values { |pairs| pairs.map(&:last).uniq }
  end

  def resource_schema(resource_path, actions)
    controller = "#{resource_path}_controller".camelize.constantize
    model = controller.model
    required = required_attribute_names(model)

    {
      resource: resource_path.delete_prefix("api/"),
      key: controller.key_attribute,
      actions:,
      attributes: controller.visible_attributes.map { attribute_schema(model, it, writable: controller.writable_attributes.include?(it.to_sym), required: required.include?(it)) }
    }
  end

  def attribute_schema(model, name, writable:, required:)
    {
      name:,
      type: model.type_for_attribute(name).type,
      writable:,
      required: writable && required,
      values: model.defined_enums[name]&.keys
    }.compact
  end

  def required_attribute_names(model)
    refused_blanks = model.new.tap(&:validate).errors.select { it.type == :blank }.map { it.attribute.to_s }
    foreign_keys = model.reflect_on_all_associations(:belongs_to).to_h { [it.name.to_s, it.foreign_key] }
    not_null_names = model.columns.select { !it.null && it.default.nil? }.map(&:name)

    not_null_names | refused_blanks.map { foreign_keys.fetch(it, it) }
  end
end
