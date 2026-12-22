class JobReviewAgent::FundingStageTool < RubyLLM::Tool
  description "Looks up the funding stage and the size of the company that posted the role, which the board shows. Takes no arguments. Call it only for a role that you approve."

  def initialize(company)
    super()
    @company = company
  end

  def execute = CompanyStageAgent.research!(@company).to_h
end
