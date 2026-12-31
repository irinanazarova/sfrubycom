class BenchmarkReport < Data.define(:built_on, :measured_on, :machine_name, :machine, :ruby, :ruby_short, :python, :python_short,
  :python_web_builds_count, :python_small_program_builds_count, :zjit_call_threshold, :source_url, :tokens, :race, :small_programs,
  :web_workloads, :frameworks)
  TIE_MARGIN = 0.05

  Comparison = Data.define(:name, :ruby_speedup) do
    def outcome
      if ruby_speedup > 1 + TIE_MARGIN then :ruby_faster
      elsif ruby_speedup < 1 - TIE_MARGIN then :python_faster
      else :tie
      end
    end

    def python_speedup = 1 / ruby_speedup
  end

  SmallProgram = Data.define(:name, :ruby_ms, :python_ms, :ruby_yjit_ms) do
    def comparison = Comparison.new(name:, ruby_speedup: python_ms.fdiv(ruby_ms))

    def yjit_comparison = Comparison.new(name:, ruby_speedup: python_ms.fdiv(ruby_yjit_ms))

    delegate :ruby_speedup, :python_speedup, :outcome, to: :comparison
  end

  Workload = Data.define(:name, :task, :shipped_speedup, :tuned_speedup) do
    def comparison(build) = Comparison.new(name:, ruby_speedup: public_send(:"#{build}_speedup"))
  end

  Race = Data.define(:workload, :task, :ruby_ms, :python_ms) do
    def ruby_total_ms = ruby_ms.sum

    def python_total_ms = python_ms.sum
  end

  Tokens = Data.define(:tokenizers, :ported_ratios, :rosetta_tasks_count, :rosetta_ratio) do
    def ported_savings = ported_ratios.map { 1 - it }.sort

    def rosetta_saving = 1 - rosetta_ratio
  end

  Framework = Data.define(:key, :name, :server, :rps, :memory_mb, :rounds_count, :note, :rps_vs_fastapi, :memory_vs_fastapi, :version, :runtime) do
    def initialize(key:, name:, server:, rps: nil, memory_mb: nil, rounds_count: nil, note: nil, rps_vs_fastapi: nil, memory_vs_fastapi: nil, version: nil, runtime: nil) = super

    def versioned_name = [name, version].compact.join(" ")

    def rps_vs(other) = rps.fdiv(other.rps)

    def memory_vs(other) = memory_mb.fdiv(other.memory_mb)

    def measured_with_fastapi? = !rps.nil?
  end

  Frameworks = Data.define(:first_measured_on, :measured_on, :workers_count, :machine, :workload, :ruby, :python,
    :other_machines_requests_ratios, :rows, :puma_single_thread, :django) do
    def initialize(rows:, puma_single_thread:, django:, **)
      super(rows: rows.map { Framework.new(**it) }, puma_single_thread: Framework.new(**puma_single_thread), django: Framework.new(**django), **)
    end

    def framework(key) = rows.find { it.key == key } || raise(KeyError, "no framework row with the key #{key}")

    def fastapi = framework("fastapi")

    def rails_as_shipped = framework("rails_shipped")

    def rails_on_pitchfork = framework("rails_pitchfork")

    def roda = framework("roda")

    def rows_measured_with_fastapi = rows.select(&:measured_with_fastapi?)

    def ratio(row, measure)
      case measure
      in :requests then row.rps_vs_fastapi || row.rps_vs(fastapi)
      in :memory then row.memory_vs_fastapi || row.memory_vs(fastapi)
      end
    end

    def requests_ratio(row) = ratio(row, :requests)

    def memory_ratio(row) = ratio(row, :memory)

    def other_machines_requests_ratio = other_machines_requests_ratios.sum.fdiv(other_machines_requests_ratios.size)
  end

  def self.ruby_vs_python
    @ruby_vs_python ||= new(**YAML.load_file(Rails.root.join("config/ruby_vs_python.yml"), symbolize_names: true, permitted_classes: [Date]))
  end

  def initialize(tokens:, race:, small_programs:, web_workloads:, frameworks:, **)
    super(
      tokens: Tokens.new(**tokens),
      race: Race.new(**race),
      small_programs: small_programs.map { SmallProgram.new(**it) },
      web_workloads: web_workloads.map { Workload.new(**it) },
      frameworks: Frameworks.new(**frameworks),
      **
    )
  end

  def race_workload = web_workloads.find { it.name == race.workload }

  def small_program_wins = small_programs.count { it.outcome == :ruby_faster }

  def yjit_small_program_wins = small_programs.count { it.yjit_comparison.outcome == :ruby_faster }

  def small_program_losses = small_programs.select { it.outcome == :python_faster }

  def small_programs_fastest_first = small_programs.sort_by { -it.ruby_speedup }

  def small_program_median_speedup = median(small_programs.map(&:ruby_speedup))

  def yjit_small_program_median_speedup = median(small_programs.map { it.yjit_comparison.ruby_speedup })

  def web_score(build) = web_workloads.map { it.comparison(build).outcome }.tally

  def python_wins(build) = web_workloads.map { it.comparison(build) }.select { it.outcome == :python_faster }

  private

  def median(values)
    sorted = values.sort
    middle = sorted.size / 2
    sorted.size.even? ? (sorted[middle - 1] + sorted[middle]) / 2 : sorted[middle]
  end
end
