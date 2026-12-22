class ApplicationForm
  include ActiveModel::API
  include ActiveModel::Attributes
  include ActiveModel::Attributes::Normalization

  class << self
    def model_name
      @model_name ||= ActiveModel::Name.new(self, nil, name.sub(/Form$/, ""))
    end

    def model_name=(name)
      @model_name = ActiveModel::Name.new(self, nil, name)
    end

    def from(params) = new(params.permit(attribute_names))
  end

  def save
    return false unless valid?

    ApplicationRecord.transaction { submit! }
  end

  private

  def submit!
    raise NotImplementedError
  end
end
