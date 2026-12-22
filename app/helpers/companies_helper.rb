module CompaniesHelper
  def logo_card_size(company)
    width, height = company.logo.metadata.values_at(:width, :height)
    return {} unless width && height

    max_width, max_height = company.logo.variant(:card).variation.transformations.fetch(:resize_to_limit)
    scale = [max_width.fdiv(width), max_height.fdiv(height), 1].min
    {width: (width * scale).round, height: (height * scale).round}
  end
end
