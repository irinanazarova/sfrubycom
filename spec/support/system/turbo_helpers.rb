module TurboHelpers
  def have_turbo_stream_connected(*streamables)
    selector = "turbo-cable-stream-source[connected]"
    selector += %([signed-stream-name="#{Turbo::StreamsChannel.signed_stream_name(streamables)}"]) if streamables.any?

    have_css(selector, visible: :all)
  end
end

RSpec.configure do |config|
  config.include TurboHelpers, type: :system
end
