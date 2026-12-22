class HandledErrorLog
  RECORDS_OF_THE_RUN = %i[controller job].freeze

  def report(error, handled:, context:, **)
    return unless handled

    Rails.logger.error("Handled #{error.class}: #{error.message} #{context.except(*RECORDS_OF_THE_RUN)} #{error.backtrace&.first}")
  end
end

Rails.error.subscribe(HandledErrorLog.new)
