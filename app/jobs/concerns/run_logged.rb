module RunLogged
  extend ActiveSupport::Concern

  included do
    around_perform :log_run
  end

  private

  attr_accessor :run_comment

  def log_run
    self.run_comment = nil
    run = keep_working { BotRun.create!(bot: self.class.name.underscore.delete_suffix("_job")) }
    yield
    keep_working { run&.succeed!(comment: run_comment) }
  rescue => error
    keep_working { run&.fail!(error, comment: run_comment) }
    raise
  end

  def keep_working(&) = Rails.error.handle(ActiveRecord::ActiveRecordError, &)
end
