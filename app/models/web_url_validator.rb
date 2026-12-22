class WebUrlValidator < ActiveModel::EachValidator
  FORMAT = %r{\Ahttps?://\S+\z}

  def validate_each(record, attribute, value)
    record.errors.add(attribute, :invalid) unless FORMAT.match?(value) && URI.parse(value).host.present?
  rescue URI::InvalidURIError
    record.errors.add(attribute, :invalid)
  end
end
