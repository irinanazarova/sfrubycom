class CheckInsImportJob < ApplicationJob
  GATHERINGS_PER_RUN = 10

  queue_as :default

  def perform
    return unless LumaConfig.configured?

    import = CheckIn::LumaImport.new
    CheckIn.due_gatherings.first(GATHERINGS_PER_RUN).each do |gathering|
      import.call(gathering)
    rescue Luma::Client::RateLimited => error
      Rails.error.report(error)
      break
    rescue => error
      gathering.record_failed_check_ins_import!
      Rails.error.report(error, context: {gathering: gathering.to_gid.to_s})
    end
  end
end
