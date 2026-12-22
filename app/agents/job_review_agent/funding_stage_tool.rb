class JobReviewAgent::FundingStageTool < RubyLLM::Tool
  description "Looks up the funding stage of the company that posted the role. Takes no arguments. Call it only when the inclusion policy depends on the stage."

  def initialize(company)
    super()
    @company = company
  end

  def execute = CompanyStageAgent.research!(@company).to_h
end
