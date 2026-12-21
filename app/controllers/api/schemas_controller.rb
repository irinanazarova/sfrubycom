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

    {
      resource: resource_path.delete_prefix("api/"),
      key: controller.key_attribute,
      actions:,
      attributes: model.column_names.map { attribute_schema(model, it, writable: controller.writable_attributes.include?(it.to_sym)) }
    }
  end

  def attribute_schema(model, name, writable:)
    {
      name:,
      type: model.type_for_attribute(name).type,
      writable:,
      required: writable && required?(model, name),
      values: model.defined_enums[name]&.keys
    }.compact
  end

  def required?(model, name)
    column = model.columns_hash[name]
    (!column.null && column.default.nil?) || model.validators_on(name).any?(ActiveRecord::Validations::PresenceValidator)
  end
end
