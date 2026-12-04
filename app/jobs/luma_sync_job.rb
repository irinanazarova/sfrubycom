class LumaSyncJob < ApplicationJob
  queue_as :default

  def perform
    return unless LumaConfig.configured?

    Event::LumaSync.new.call
  end
end
