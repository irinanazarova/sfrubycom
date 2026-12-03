module HerbExt
  module TurboStreams
    def herb_state(target, **values) = turbo_stream_action_tag(:herb_state, target:, values: values.to_json)

    def herb_state_all(targets, **values) = turbo_stream_action_tag(:herb_state, targets:, values: values.to_json)
  end
end
