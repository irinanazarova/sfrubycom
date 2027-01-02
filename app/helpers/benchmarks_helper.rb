module BenchmarksHelper
  SPOTLIGHT_CUBE_SIZE_PX = 16
  SPOTLIGHT_CUBES_PER_1X = 5

  SpeedupRow = Data.define(:name, :figure, :ratio, :material)

  def percent_difference(ratio)
    percent = whole_percent_from_one(ratio)
    if percent.zero?
      "the same"
    else
      "#{percent}% #{(ratio < 1) ? "less" : "more"}"
    end
  end

  def signed_percent_difference(ratio)
    percent = whole_percent_from_one(ratio)
    if percent.zero?
      "0%"
    else
      "#{(ratio < 1) ? "−" : "+"}#{percent}%"
    end
  end

  def times_label(ratio) = "#{number_with_precision(ratio, precision: 2, strip_insignificant_zeros: true)}x"

  def whole_percent(share) = "#{(share * 100).round}%"

  def token_saving_range(tokens) = tokens.ported_savings.map { "#{number_with_precision(it * 100, precision: 1, strip_insignificant_zeros: true)}%" }.uniq.join(" to ")

  def speed_headline(report) = "Ruby with ZJIT is #{times_label(report.small_program_median_speedup.round)} faster than CPython at the median of #{report.small_programs.size} benchmarks"

  def frameworks_headline(frameworks) = "Rails served #{against_fastapi(frameworks.requests_ratio(frameworks.rails_as_shipped), "requests")} on the same blog"

  def against_fastapi(ratio, amount)
    percent = whole_percent_from_one(ratio)
    if percent.zero?
      "as many #{amount} as FastAPI"
    else
      "#{percent}% #{(ratio < 1) ? "fewer" : "more"} #{amount} than FastAPI"
    end
  end

  def memory_comparison(ratio) = ((ratio - 1).abs <= BenchmarkReport::TIE_MARGIN) ? "the same memory" : "#{percent_difference(ratio)} memory"

  def short_answer(report)
    frameworks = report.frameworks
    "On development builds, #{report.ruby_short} with ZJIT beats #{report.python_short} on #{report.small_program_wins} of the " \
      "#{report.small_programs.size} Are We Fast Yet benchmarks and is #{times_label(report.small_program_median_speedup.round)} faster " \
      "at the median (#{times_label(report.yjit_small_program_median_speedup.round(1))} with YJIT). On released versions, with the " \
      "defaults of rails new and #{frameworks.workers_count} workers each, Rails serves " \
      "#{against_fastapi(frameworks.requests_ratio(frameworks.rails_as_shipped), "requests a second")} in #{memory_comparison(frameworks.memory_ratio(frameworks.rails_as_shipped))}."
  end

  def benchmark_figures(report)
    frameworks = report.frameworks
    [
      {figure: times_label(report.small_program_median_speedup.round), text: "Ruby with ZJIT against CPython, development builds, at the median of #{report.small_programs.size} Are We Fast Yet benchmarks"},
      {figure: signed_percent_difference(frameworks.requests_ratio(frameworks.rails_as_shipped)), text: "requests a second for Rails against FastAPI, the same blog on the same machine, in #{memory_comparison(frameworks.memory_ratio(frameworks.rails_as_shipped))}"}
    ]
  end

  def measurement_period(frameworks)
    first, last = frameworks.first_measured_on, frameworks.measured_on
    return last.to_fs(:long) if first == last
    return "#{first.to_fs(:long)} and #{last.to_fs(:long)}" unless first.beginning_of_month == last.beginning_of_month

    "#{first.strftime("%B")} #{first.day} and #{last.day}, #{last.year}"
  end

  def small_program_rows(report)
    report.small_programs_fastest_first.map do |program|
      SpeedupRow.new(
        name: program.name,
        figure: "#{number_with_precision(program.ruby_speedup, precision: 2)}x",
        ratio: program.ruby_speedup,
        material: (program.outcome == :ruby_faster) ? :ruby : :stone
      )
    end
  end

  def framework_rows(frameworks, measure, rows: frameworks.rows_measured_with_fastapi)
    rows.sort_by { -frameworks.ratio(it, measure) }.map do |row|
      SpeedupRow.new(
        name: [row.name, row.note].compact.join(" "),
        figure: (measure == :requests) ? "#{number_with_delimiter(row.rps)}/s" : "#{row.memory_mb} MB",
        ratio: frameworks.ratio(row, measure),
        material: (row == frameworks.fastapi) ? :stone : :ruby
      )
    end
  end

  def speedup_bars(rows) = rows.map { VoxelBarChart::Bar.new(label: "#{it.name} #{it.figure}", value: it.ratio, material: it.material) }

  def framework_chart_title(measure)
    case measure
    in :requests then "Requests per second, against FastAPI"
    in :memory then "Memory, against FastAPI: lower is better"
    end
  end

  def framework_duel(frameworks)
    frameworks.duel.map do |row|
      VoxelDuel::Tower.new(
        name: row.versioned_name,
        detail: row.runtime,
        figure: "#{number_with_delimiter(row.rps)}/s",
        value: frameworks.requests_ratio(row),
        material: (row == frameworks.fastapi) ? :stone : :ruby
      )
    end
  end

  def small_program_chart(report)
    {
      bars: speedup_bars(small_program_rows(report)),
      tie_label: report.python,
      series_label: "#{report.ruby}, ZJIT on: #{times_label(report.small_program_median_speedup.round)} faster at the median",
      notes: [small_program_title(report)]
    }
  end

  def small_program_speedups(report)
    {rows: small_program_rows(report), title: "Ruby's speed against #{report.python}", tie_name: "a tie", median: report.small_program_median_speedup}
  end

  def framework_speedups(frameworks, measure, rows: frameworks.rows_measured_with_fastapi)
    {rows: framework_rows(frameworks, measure, rows:), title: framework_chart_title(measure), tie_name: "FastAPI"}
  end

  def small_program_caption(report)
    [
      "#{small_program_title(report)}. ",
      "#{report.ruby} with ZJIT; #{report.python}, the fastest of #{report.python_small_program_builds_count} builds, JIT on or off. ",
      "One #{report.machine_name}, #{report.measured_on.strftime("%B %Y")}. ",
      "PyPy and TruffleRuby are faster than both on these programs; this compares each language's main implementation, CRuby with ZJIT turned on and CPython. ",
      {link: AppConfig.canonical_url(ruby_vs_python_path).delete_prefix("https://").delete_prefix("http://"), href: AppConfig.canonical_url(ruby_vs_python_path)}
    ]
  end

  def framework_chart(frameworks, measure)
    {
      bars: speedup_bars(framework_rows(frameworks, measure)),
      tie_label: "FastAPI",
      notes: [framework_chart_title(measure)],
      cube_size_px: SPOTLIGHT_CUBE_SIZE_PX,
      cubes_per_1x: SPOTLIGHT_CUBES_PER_1X
    }
  end

  def framework_rounds(rows)
    counts = rows.map(&:rounds_count).uniq.sort
    counts.one? ? counts.first.to_s : "#{counts.first} to #{counts.last}"
  end

  def framework_servers(frameworks) = frameworks.rows.map { "#{[it.name, it.note].compact.join(" ")} (#{it.server})" }.join("; ")

  private

  def small_program_title(report) = "Ruby against CPython on #{report.small_programs.size} Are We Fast Yet benchmarks"

  def whole_percent_from_one(ratio) = ((ratio - 1).abs * 100).round
end
