class CompanyStageAgent < ApplicationAgent
  MAX_WEB_SEARCHES = 4
  UNKNOWN = "unknown"
  MAX_EVIDENCE_LENGTH = 300

  Finding = Data.define(:funding_stage, :growth_stage, :evidence) do
    def self.parse(text)
      last_line = ->(label) { text.to_s.scan(/\b#{label}:[ *`]*(.+)/i).flatten.last&.strip }
      stage = ->(label) { last_line[label]&.downcase&.slice(/\A\w+/) }

      new(
        funding_stage: (Company::FUNDING_STAGES & [stage["funding stage"]]).first,
        growth_stage: (Company::GROWTH_STAGES & [stage["growth stage"]]).first,
        evidence: last_line["evidence"]&.truncate(MAX_EVIDENCE_LENGTH)
      )
    end
  end

  instructions funding_stages: -> { [*Company::FUNDING_STAGES, UNKNOWN] }, growth_stages: -> { [*Company::GROWTH_STAGES, UNKNOWN] }

  model { JobBoardConfig.review_model }
  max_output_tokens 8_000

  inputs :company

  provider_tools web_search: {max_uses: MAX_WEB_SEARCHES}

  def self.research!(company)
    answer = RubyLLM.workflow("company_stage", id: "company-#{company.id}") { new(company:).research.content }

    Finding.parse(answer).tap { company.fill_in!(funding_stage: it.funding_stage, growth_stage: it.growth_stage) }
  end

  def research = ask({name: company.name, url: company.url, job_boards: company.job_boards.map(&:url)}.to_json)
end
