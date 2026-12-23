class Job::Board
  INDUSTRY_FACET = "industry"
  FACET_READERS = {
    "worktype" => ->(job) { job.work_types },
    "geo" => ->(job) { job.geos },
    "level" => ->(job) { [job.level] },
    INDUSTRY_FACET => ->(job) { [job.company.industry&.parameterize].compact },
    "stage" => ->(job) { [job.company.growth_stage].compact }
  }.freeze
  FACETS = FACET_READERS.keys.freeze
  FACET_ORDERS = {"worktype" => Job::WORK_TYPES, "geo" => Job::GEOS, "level" => Job::LEVELS, "stage" => Company::GROWTH_STAGES}.freeze
  SALARY_FACET = "salary"
  SEARCH_PARAM = "q"
  COMPANY_PARAM = "company"
  PARAMS = [*FACETS, SALARY_FACET, SEARCH_PARAM, COMPANY_PARAM].freeze
  VALUE_SEPARATOR = ","
  SALARY_FLOORS_THOUSAND_USD = [120, 150, 180, 200].freeze

  Option = Data.define(:value, :name, :count, :selected)
  Facet = Data.define(:key, :options)

  def self.normalize_query(query) = new([], filters: Rack::Utils.parse_query(query), featured_company_ids: []).query_string

  def initialize(jobs, filters: {}, featured_company_ids: Company.featured_on_job_board.ids)
    @featured_company_ids = featured_company_ids.to_set
    @jobs = jobs.to_a.sort_by.with_index { |job, index| [pin_group(job), index] }
    @selected = FACETS.index_with { filters[it].to_s.split(VALUE_SEPARATOR).compact_blank.to_set }
    @salary_floor_thousand_usd = Integer(filters[SALARY_FACET].to_s, exception: false)
    @query = filters[SEARCH_PARAM].to_s.strip
    @company_slug = filters[COMPANY_PARAM].presence
  end

  attr_reader :jobs, :query, :company_slug

  def results = @results ||= jobs.select { matches?(it) }

  def total_count = jobs.size

  def company_count = jobs.map(&:company_id).uniq.size

  def entry_level_count = jobs.count(&:entry_level?)

  def selected_count = @selected.values.sum(&:size) + [@salary_floor_thousand_usd, company_slug].compact.size

  def filtered? = selected_count.positive? || terms.any?

  def promoted?(job) = @featured_company_ids.include?(job.company_id) || job.featured?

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

  def params = {**FACETS.index_with { @selected[it].sort.join(VALUE_SEPARATOR) }, SALARY_FACET => @salary_floor_thousand_usd&.to_s, SEARCH_PARAM => query, COMPANY_PARAM => company_slug}.compact_blank

  def query_string = params.to_query

  def params_toggling(facet, value)
    return params.merge(SALARY_FACET => (value unless value == @salary_floor_thousand_usd.to_s)).compact_blank if facet == SALARY_FACET

    toggled = @selected[facet].include?(value) ? @selected[facet] - [value] : @selected[facet] + [value]
    params.merge(facet => toggled.sort.join(VALUE_SEPARATOR)).compact_blank
  end

  private

  def pin_group(job)
    pinned = [@featured_company_ids.include?(job.company_id), job.entry_level?, job.featured?]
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
    Option.new(value:, name: (industry_names[value] if facet == INDUSTRY_FACET), count:, selected:)
  end

  def facet_values_in_order(facet)
    present = jobs.flat_map { facet_values(it, facet) }
    return most_common_first(present) if facet == INDUSTRY_FACET

    FACET_ORDERS.fetch(facet) & present
  end

  def most_common_first(values) = values.tally.sort_by { |value, count| [-count, value] }.map(&:first)

  def facet_values(job, facet)
    @facet_values ||= {}
    @facet_values[[job, facet]] ||= FACET_READERS.fetch(facet).call(job)
  end

  def industry_names = @industry_names ||= jobs.filter_map { it.company.industry }.index_by(&:parameterize)

  def matches?(job, selected: @selected, salary_floor_thousand_usd: @salary_floor_thousand_usd)
    selected.all? { |facet, values| values.empty? || values.intersect?(facet_values(job, facet).to_set) } &&
      (salary_floor_thousand_usd.nil? || pays_at_least?(job, salary_floor_thousand_usd)) &&
      terms.all? { search_text(job).include?(it) } &&
      (company_slug.nil? || job.company.slug == company_slug)
  end

  def pays_at_least?(job, floor_thousand_usd) = job.salary_ceiling_usd.to_f >= floor_thousand_usd * Job::USD_PER_SALARY_UNIT.fetch("k")

  def search_text(job)
    @search_text ||= {}
    @search_text[job] ||= [job.title, job.company.name, job.location, *job.chips, job.company.industry, job.company.growth_stage, job.description]
      .compact.join(" ").downcase
  end
end
