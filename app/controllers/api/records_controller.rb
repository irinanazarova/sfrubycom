class Api::RecordsController < Api::BaseController
  DEFAULT_LIMIT = 100
  MAX_LIMIT = 500
  MAX_OFFSET = 1_000_000
  LEADING_ISO_DATE = /\A\d{4}-\d{2}-\d{2}/
  WHOLE_NUMBER = /\A-?\d+\z/
  BOOLEANS = [true, false, "true", "false"].freeze

  class_attribute :model
  class_attribute :key_attribute, default: :id
  class_attribute :writable_attributes, default: []
  class_attribute :hidden_attributes, default: []

  def self.visible_attributes = model.column_names - hidden_attributes.map(&:to_s)

  before_action :set_record, only: %i[show update revisions]
  before_action :reject_unknown_attributes, :reject_malformed_values, only: %i[create update]

  def index
    render json: model.where(request.query_parameters.slice(*self.class.visible_attributes)).order(:id).limit(limit).offset(offset), only: self.class.visible_attributes
  end

  def show
    render json: @record, only: self.class.visible_attributes
  end

  def create
    save_and_render model.new(record_params), status: :created
  end

  def update
    @record.assign_attributes(record_params)
    save_and_render @record, status: :ok
  end

  def revisions
    render json: @record.revisions.newest_first.as_json(only: %i[id action changeset created_at author_name])
  end

  private

  def set_record
    @record = model.find_by!(key_attribute => params[:id])
  end

  def record_params = params.expect(attributes: writable_attributes.map { list_attribute?(it) ? {it => []} : it })

  def list_attribute?(name) = model.type_for_attribute(name).type == :json

  def reject_unknown_attributes
    unknown = sent_attributes.keys - writable_attributes.map(&:to_s)
    return if unknown.empty?

    render json: {error: "Not writable: #{unknown.join(", ")}", writable: writable_attributes}, status: :unprocessable_content
  end

  def reject_malformed_values
    malformed = sent_attributes.keys.reject { well_formed?(model.type_for_attribute(it), sent_attributes[it]) }
    return if malformed.empty?

    names_with_types = malformed.map { "#{it} (#{model.type_for_attribute(it).type})" }.join(", ")
    render json: {error: "Malformed: #{names_with_types}. A date starts as 2026-12-31, a boolean is true or false, and json is a list of plain values, [] to empty it."}, status: :unprocessable_content
  end

  def well_formed?(type, value)
    return value.is_a?(Array) && value.all? { plain?(it) } if type.type == :json
    return true if value.nil? || value == ""

    case type.type
    when :date, :datetime then value.is_a?(String) && calendar_date?(value[LEADING_ISO_DATE]) && type.cast(value).present?
    when :integer then WHOLE_NUMBER.match?(value.to_s)
    when :boolean then BOOLEANS.include?(value)
    else plain?(value)
    end
  end

  def calendar_date?(text) = ActiveModel::Type::Date.new.cast(text).present?

  def plain?(value) = !value.is_a?(Array) && !value.is_a?(ActionController::Parameters)

  def sent_attributes
    attributes = params[:attributes]
    attributes.is_a?(ActionController::Parameters) ? attributes : {}
  end

  def save_and_render(record, status:)
    if record.save_with_revision(api_token:)
      render json: record, only: self.class.visible_attributes, status:
    else
      render json: {errors: record.errors.group_by_attribute.transform_values { it.map(&:full_message) }}, status: :unprocessable_content
    end
  end

  def limit = params.fetch(:limit, DEFAULT_LIMIT).to_i.clamp(1, MAX_LIMIT)

  def offset = params[:offset].to_i.clamp(0, MAX_OFFSET)
end
