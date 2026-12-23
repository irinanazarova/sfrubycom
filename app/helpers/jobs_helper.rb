module JobsHelper
  def job_filter_label(facet, value)
    case facet
    when Job::Board::INDUSTRY_FACET then industry_name(value)
    when Job::Board::SALARY_FACET then t("jobs.filters.salary_floor", thousand_usd: value)
    when Job::Board::COMPANY_PARAM then company_name(value)
    when Job::Board::SEARCH_PARAM then "“#{value}”"
    else t("jobs.filters.#{facet}.#{value}", default: value.titleize)
    end
  end

  def job_filters_in_words(filters)
    labels = filters.flat_map do |facet, value|
      values = (facet == Job::Board::SEARCH_PARAM) ? [value] : value.split(Job::Board::VALUE_SEPARATOR)
      values.map { job_filter_label(facet, it) }
    end
    labels.join(", ").presence || t("jobs.filters.none")
  end

  def job_details(job) = [job.company.name, job.location, (job.salary if job.disclosed_salary?)].compact.join(" · ")

  private

  def company_name(slug)
    @company_names ||= Company.pluck(:slug, :name).to_h
    @company_names.fetch(slug) { slug.titleize }
  end

  def industry_name(param)
    @industry_names ||= Company.industries.index_by(&:parameterize)
    @industry_names.fetch(param) { param.titleize }
  end
end
