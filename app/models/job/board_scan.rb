class Job::BoardScan
  Result = Data.define(:proposed, :gone, :failed_boards)

  NUMERIC_ID = /\A\d+\z/
  NUMERIC_ID_BOUNDARY = "[^0-9]"
  ID_BOUNDARY = "[^0-9A-Za-z-]"
  MIN_POSTING_PATH_SEGMENTS = 2

  READ_BOARD = ->(board) { JobBoards.reader(board.kind).postings(board.org) }

  def initialize(at: Time.current, read_board: READ_BOARD)
    @at = at
    @read_board = read_board
  end

  def call
    JobBoard.track_job_urls
    @known_urls_and_ids = Job.pluck(:url, :board_posting_id).flatten.compact.join("\n")
    live_jobs_by_board = Job.live.group_by { JobBoard.locate(it.url) }
    result = Result.new(proposed: [], gone: [], failed_boards: [])

    JobBoard.includes(:company).find_each do |board|
      postings = read_board.call(board)
      if postings.nil?
        board.update!(failed_at: at)
        result.failed_boards << board
        next
      end

      board.transaction do
        result.proposed.concat(postings.select { Job::PostingFit.fits?(it) && !known?(it.id) }.map { propose(board, it) })
        result.gone.concat(mark_gone(live_jobs_by_board.fetch(board.location, []), postings))
        board.update!(scanned_at: at)
      end
    rescue ActiveRecord::RecordInvalid, URI::InvalidURIError
      board.update!(failed_at: at)
      result.failed_boards << board
    end
    result
  end

  private

  attr_reader :at, :read_board, :known_urls_and_ids

  def known?(posting_id) = mentions?(known_urls_and_ids, posting_id)

  def mentions?(text, id)
    boundary = NUMERIC_ID.match?(id) ? NUMERIC_ID_BOUNDARY : ID_BOUNDARY
    /(?:\A|#{boundary})#{Regexp.escape(id)}(?:\z|#{boundary})/.match?(text.to_s)
  end

  def propose(board, posting)
    board.update!(company: Company.identify_or_create!(posting.company_name || board.org)) if board.company.nil?
    @known_urls_and_ids += "\n#{posting.id}"
    Job.create!(slug: Job.unused_slug("#{posting.title.parameterize}-#{board.company.slug}"), company: board.company,
      title: posting.title, location: posting.location.presence, salary: posting.pay, url: posting.url,
      posted_on: posting.published_on, board_posting_id: posting.id)
  end

  def mark_gone(jobs, postings)
    jobs.filter_map do |job|
      if postings.any? { job.board_posting_id == it.id || mentions?(job.url, it.id) }
        job.update!(gone_from_board_at: nil) if job.gone_from_board_at?
        nil
      elsif names_a_posting?(job)
        job.update!(gone_from_board_at: at) unless job.gone_from_board_at?
        job
      end
    end
  end

  def names_a_posting?(job) = job.board_posting_id.present? || URI(job.url).path.split("/").compact_blank.size >= MIN_POSTING_PATH_SEGMENTS
end
