class JobReviewAgent < ApplicationAgent
  class UnusableAnswer < StandardError; end

  MAX_POSTING_TEXT_LENGTH = 15_000
  MAX_TOOL_ROUNDS = 2
  UNLISTED_INDUSTRY = "unlisted"

  instructions chip_kinds: -> { Job::CHIP_KINDS }, employment_types: -> { Job::EMPLOYMENT_TYPES },
    unlisted_industry: -> { UNLISTED_INDUSTRY },
    max_chips: -> { Job::Suggestion::MAX_CHIPS }

  model { JobBoardConfig.review_model }
  max_output_tokens 16_000

  inputs :job, :posting

  tools { [(FundingStageTool.new(job.company) if job.company.early_stage_unclear? && !job.company.supports_community?)].compact }
  tool_options rounds: MAX_TOOL_ROUNDS

  schema do
    string :decision, enum: Job::Suggestion::DECISIONS
    string :reason, description: "A few words, at most #{Job::Suggestion::MAX_REASON_LENGTH} characters"
    optional(:location) { string }
    optional(:salary) { string }
    optional(:employment_type) { string enum: Job::EMPLOYMENT_TYPES }
    optional(:description, description: "2 or 3 sentences, at most #{Job::Suggestion::MAX_DESCRIPTION_LENGTH} characters, with no link") { string }
    array :chips do
      string enum: Job::CHIPS
    end
    boolean :entry_level
    string :industry, enum: [*Company.industries, UNLISTED_INDUSTRY]
  end

  def self.review!(job)
    postings = job.fetch_board_postings
    return if postings.nil?

    posting = postings.find { it.id == job.board_posting_id }
    return job.suggest!(Job::Suggestion.closed) if posting.nil?
    return if posting.text.blank?

    suggestion = Job::Suggestion.new(answer_about(job, posting).slice(*Job::Suggestion.attribute_names))
    raise UnusableAnswer, suggestion.errors.full_messages.to_sentence if suggestion.invalid?

    job.suggest!(suggestion, posting:)
  end

  def self.answer_about(job, posting)
    answer = RubyLLM.workflow("job_review", id: "job-#{job.id}") { new(job:, posting:).review.parsed }
    answer.is_a?(Hash) ? answer : raise(UnusableAnswer, "Not a JSON object")
  rescue JSON::ParserError
    raise UnusableAnswer, "Not JSON"
  end
  private_class_method :answer_about

  def review = ask({company: company_facts, listed_jobs:, posting: posting_facts}.to_json)

  private

  def company_facts
    company = job.company
    company.slice(:name, :url, :funding_stage, :growth_stage, :funding, :valuation_usd, :industry)
      .merge(supports_community: company.supports_community?, ruby_evidence: company.job_boards.pluck(:evidence).compact_blank)
  end

  def listed_jobs = job.company.jobs.where(status: %w[live held]).order(:id).map { it.slice(:title, :location, :status, :url) }

  def posting_facts
    {title: posting.title, department: posting.department, location: posting.location, pay: posting.pay,
     url: posting.url, text: posting.text.first(MAX_POSTING_TEXT_LENGTH)}
  end
end
