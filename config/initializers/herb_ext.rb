Rails.application.config.to_prepare do
  Turbo::Streams::TagBuilder.include(HerbExt::TurboStreams)
end
