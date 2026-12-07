class Job::Board
  FACETS = %w[worktype geo level industry stage].freeze
  SALARY_FACET = "salary"
  SEARCH_PARAM = "q"
  PARAMS = [*FACETS, SALARY_FACET, SEARCH_PARAM].freeze
  VALUE_SEPARATOR = ","
  SALARY_FLOORS_THOUSAND_USD = [120, 150, 180, 200].freeze

  Option = Data.define(:value, :name, :count, :selected)
  Facet = Data.define(:key, :options)

  def initialize(jobs, filters: {}, sponsor_ids: Company.job_board_sponsors.ids)
    @sponsor_ids = sponsor_ids.to_set
    @jobs = jobs.to_a.sort_by.with_index { |job, index| [pin_group(job), index] }
    @selected = FACETS.index_with { filters[it].to_s.split(VALUE_SEPARATOR).compact_blank.to_set }
    @salary_floor_thousand_usd = Integer(filters[SALARY_FACET].to_s, exception: false)
    @query = filters[SEARCH_PARAM].to_s.strip
  end

  attr_reader :jobs, :query

  def results = @results ||= jobs.select { matches?(it) }

  def total_count = jobs.size

  def company_count = jobs.map(&:company_id).uniq.size

  def entry_level_count = jobs.count(&:entry_level?)

  def selected_count = @selected.values.sum(&:size) + (@salary_floor_thousand_usd ? 1 : 0)

  def filtered? = selected_count.positive? || terms.any?

  def promoted?(job) = @sponsor_ids.include?(job.company_id) || job.featured?

  def facets
    @facets ||= FACETS.filter_map do |facet|
      values = facet_values_in_order(facet)
      next unless values.many?

      Facet.new(key: facet, options: values.map { option(facet, it) })
    end
  end

  def salary_facet
    floors = SALARY_FLOORS_THOUSAND_USD.select { |floor| jobs.any? { pays_at_least?(it, floor) } }
    options = floors.map do |floor|
      selected = floor == @salary_floor_thousand_usd
      count = selected ? results.size : jobs.count { matches?(it, salary_floor_thousand_usd: floor) }
      Option.new(value: floor.to_s, name: nil, count:, selected:)
    end
    Facet.new(key: SALARY_FACET, options:)
  end

  def params = {**FACETS.index_with { @selected[it].sort.join(VALUE_SEPARATOR) }, SALARY_FACET => @salary_floor_thousand_usd&.to_s, SEARCH_PARAM => query}.compact_blank

  def params_toggling(facet, value)
    return params.merge(SALARY_FACET => (value unless value == @salary_floor_thousand_usd.to_s)).compact_blank if facet == SALARY_FACET

    toggled = @selected[facet].include?(value) ? @selected[facet] - [value] : @selected[facet] + [value]
    params.merge(facet => toggled.sort.join(VALUE_SEPARATOR)).compact_blank
  end

  private

  def pin_group(job)
    pinned = [@sponsor_ids.include?(job.company_id), job.entry_level?, job.featured?]
    pinned.index(true) || pinned.size
  end

  def terms = @terms ||= query.downcase.split

  def option(facet, value)
    selected = @selected[facet].include?(value)
    count = if selected
      results.count { facet_values(it, facet).include?(value) }
    else
      jobs.count { matches?(it, selected: @selected.merge(facet => @selected[facet] + [value])) }
    end
    Option.new(value:, name: (industry_names[value] if facet == "industry"), count:, selected:)
  end

  def facet_values_in_order(facet)
    present = jobs.flat_map { facet_values(it, facet) }
    case facet
    when "worktype" then Job::WORK_TYPES & present
    when "geo" then Job::GEOS & present
    when "level" then Job::LEVELS & present
    when "stage" then Company::GROWTH_STAGES & present
    when "industry" then present.tally.sort_by { |value, count| [-count, value] }.map(&:first)
    end
  end

  def facet_values(job, facet)
    @facet_values ||= {}
    @facet_values[[job, facet]] ||= case facet
    when "worktype" then job.work_types
    when "geo" then job.geos
    when "level" then [job.level]
    when "industry" then [job.company.industry&.parameterize].compact
    when "stage" then [job.company.growth_stage].compact
    end
  end

  def industry_names = @industry_names ||= jobs.filter_map { it.company.industry }.index_by(&:parameterize)

  def matches?(job, selected: @selected, salary_floor_thousand_usd: @salary_floor_thousand_usd)
    selected.all? { |facet, values| values.empty? || values.intersect?(facet_values(job, facet).to_set) } &&
      (salary_floor_thousand_usd.nil? || pays_at_least?(job, salary_floor_thousand_usd)) &&
      terms.all? { search_text(job).include?(it) }
  end

  def pays_at_least?(job, floor_thousand_usd) = job.salary_ceiling_usd.to_f >= floor_thousand_usd * Job::USD_PER_SALARY_UNIT.fetch("k")

  def search_text(job)
    @search_text ||= {}
    @search_text[job] ||= [job.title, job.company.name, job.location, *job.chips, job.company.industry, job.company.growth_stage, job.description]
      .compact.join(" ").downcase
  end
end
