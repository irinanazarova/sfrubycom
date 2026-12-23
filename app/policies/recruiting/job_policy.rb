class Recruiting::JobPolicy < Recruiting::BasePolicy
  relation_scope { |jobs| company ? jobs.live.where(company:) : jobs.none }

  def create? = company.present? && record.company == company
end
