module Avo::LinkedFilter
  def link_params(value) = {self::PARAM_KEY => Avo::Filters::BaseFilter.encode_filters({to_s => value})}
end
