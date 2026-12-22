class Job::LinkCheck
  READ_LINK = ->(url) { JobBoards::PostingLink.new(url).status }

  def initialize(at: Time.current, read_link: READ_LINK)
    @at = at
    @read_link = read_link
  end

  def call
    Job.live.reject { JobBoard.locate(it.url) }.select { gone?(it) }
  end

  private

  attr_reader :at, :read_link

  def gone?(job)
    status = read_link.call(job.url)
    job.record_posting_presence!(found: status == :open, at:) unless status == :unknown
    status == :closed
  rescue => error
    Rails.error.report(error, handled: true, context: {job: job.slug})
    false
  end
end
