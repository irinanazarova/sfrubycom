require "rails_helper"

describe BenchmarksHelper do
  describe "#small_program_caption" do
    around { |example| AppConfig.with(canonical_host: "sfruby.com", port: 443, &example) }

    it "gives the title, the versions, the machine and the date, and links the comparison page on the canonical host" do
      report = BenchmarkReport.ruby_vs_python
      caption = helper.small_program_caption(report)

      expect(caption.first).to eq("Ruby against CPython on 14 Are We Fast Yet benchmarks. ")
      expect(caption[1..2].join).to include(report.ruby, report.python, "ZJIT", report.machine_name, "December 2026")
      expect(caption.last).to eq(link: "sfruby.com/ruby-vs-python", href: "https://sfruby.com/ruby-vs-python")
    end
  end

  describe "#small_program_chart" do
    it "labels the chart with its title and both versions, the JIT included" do
      report = BenchmarkReport.ruby_vs_python
      chart = helper.small_program_chart(report)

      expect(chart[:notes]).to eq(["Ruby against CPython on 14 Are We Fast Yet benchmarks"])
      expect(chart[:tie_label]).to eq(report.python)
      expect(chart[:series_label]).to eq("#{report.ruby}, ZJIT on: 4x faster at the median")
    end
  end

  describe "#percent_difference" do
    it "rounds the difference from 1 to a whole percent" do
      expect(helper.percent_difference(0.708)).to eq("29% less")
      expect(helper.percent_difference(1.149)).to eq("15% more")
      expect(helper.percent_difference(1.004)).to eq("the same")
    end
  end

  describe "#signed_percent_difference" do
    it "signs the difference from 1 as a whole percent" do
      expect(helper.signed_percent_difference(1.4312)).to eq("+43%")
      expect(helper.signed_percent_difference(0.95)).to eq("−5%")
      expect(helper.signed_percent_difference(0.996)).to eq("0%")
    end
  end

  describe "#against_fastapi" do
    it "counts requests as more or fewer, and says as many when the difference rounds to zero" do
      expect(helper.against_fastapi(1.39, "requests")).to eq("39% more requests than FastAPI")
      expect(helper.against_fastapi(0.73, "requests")).to eq("27% fewer requests than FastAPI")
      expect(helper.against_fastapi(1.004, "requests a second")).to eq("as many requests a second as FastAPI")
    end
  end

  describe "#memory_comparison" do
    it "calls memory within the tie margin the same, and gives the difference past it" do
      expect(helper.memory_comparison(0.97)).to eq("the same memory")
      expect(helper.memory_comparison(0.689)).to eq("31% less memory")
    end
  end

  describe "#times_label" do
    it "keeps two decimals at most" do
      expect(helper.times_label(1.4867)).to eq("1.49x")
      expect(helper.times_label(3.7)).to eq("3.7x")
    end
  end

  describe "#small_program_rows" do
    it "colors only a Ruby win ruby, so a tie stands in gray under the glass" do
      programs = [BenchmarkReport::SmallProgram.new(name: "Win", ruby_ms: 10.0, python_ms: 20.0, ruby_yjit_ms: 10.0), BenchmarkReport::SmallProgram.new(name: "Tie", ruby_ms: 50.0, python_ms: 49.0, ruby_yjit_ms: 50.0)]
      report = instance_double(BenchmarkReport, small_programs_fastest_first: programs)

      expect(helper.small_program_rows(report).map { [it.name, it.figure, it.material] }).to eq([["Win", "2.00x", :ruby], ["Tie", "0.98x", :stone]])
    end
  end

  describe "#framework_rows" do
    let(:frameworks) { BenchmarkReport.ruby_vs_python.frameworks }

    it "lists the rows measured on FastAPI's machine, the biggest ratio first, with FastAPI in stone" do
      expect(helper.framework_rows(frameworks, :requests).map { [it.name, it.figure, it.material] }).to eq([["Rails on Pitchfork", "1,356/s", :ruby], ["Rails as shipped", "1,261/s", :ruby], ["FastAPI", "909/s", :stone]])
      expect(helper.framework_rows(frameworks, :memory).map(&:figure)).to eq(["888 MB", "864 MB", "612 MB"])
    end

    it "takes only the rows it is given" do
      expect(helper.framework_rows(frameworks, :requests, rows: frameworks.duel).map(&:name)).to eq(["Rails as shipped", "FastAPI"])
    end
  end

  describe "#speedup_bars" do
    it "labels each bar with the name and the figure of its row" do
      rows = [BenchmarksHelper::SpeedupRow.new(name: "FastAPI", figure: "909/s", ratio: 1.0, material: :stone)]

      expect(helper.speedup_bars(rows).map { [it.label, it.value, it.material] }).to eq([["FastAPI 909/s", 1.0, :stone]])
    end
  end

  describe "#framework_duel" do
    it "stands FastAPI first, then Rails as shipped, each with its runtime and requests a second" do
      towers = helper.framework_duel(BenchmarkReport.ruby_vs_python.frameworks)

      expect(towers.map { [it.name.split.first, it.figure, it.material] }).to eq([["FastAPI", "909/s", :stone], ["Rails", "1,261/s", :ruby]])
      expect(towers.first.value).to eq(1)
    end
  end

  describe "#short_answer" do
    it "gives the benchmark figures with both JITs, then the framework figures, in one paragraph to quote" do
      expect(helper.short_answer(BenchmarkReport.ruby_vs_python)).to eq(
        "On development builds, Ruby 4.1 with ZJIT beats CPython 3.16 on 13 of the 14 Are We Fast Yet benchmarks and is 4x faster at the median (2.8x with YJIT). " \
        "On released versions, with the defaults of rails new and 8 workers each, Rails serves 39% more requests a second than FastAPI in the same memory."
      )
    end
  end

  describe "#benchmark_figures" do
    it "gives the median speedup and the lead of Rails over FastAPI" do
      expect(helper.benchmark_figures(BenchmarkReport.ruby_vs_python).pluck(:figure)).to eq(["4x", "+39%"])
    end
  end

  describe "#measurement_period" do
    let(:frameworks) { BenchmarkReport.ruby_vs_python.frameworks }

    it "names both days of a run over two days of one month" do
      expect(helper.measurement_period(frameworks)).to eq("December 29 and 30, 2026")
    end

    it "names one day when the run started and ended on it" do
      expect(helper.measurement_period(instance_double(BenchmarkReport::Frameworks, first_measured_on: Date.new(2026, 12, 30), measured_on: Date.new(2026, 12, 30)))).to eq("December 30, 2026")
    end

    it "names both dates in full when the run crosses a month" do
      expect(helper.measurement_period(instance_double(BenchmarkReport::Frameworks, first_measured_on: Date.new(2026, 11, 30), measured_on: Date.new(2026, 12, 30)))).to eq("November 30, 2026 and December 30, 2026")
    end
  end

  describe "#framework_rounds" do
    it "gives the range of the round counts of the measured rows" do
      expect(helper.framework_rounds(BenchmarkReport.ruby_vs_python.frameworks.rows_measured_with_fastapi)).to eq("3 to 5")
    end

    it "gives one count when every row ran the same rounds" do
      expect(helper.framework_rounds(BenchmarkReport.ruby_vs_python.frameworks.duel)).to eq("5")
    end
  end

  describe "#framework_servers" do
    it "names the server of every framework row" do
      expect(helper.framework_servers(BenchmarkReport.ruby_vs_python.frameworks)).to eq("FastAPI (fastapi run, 8 workers); Rails as shipped (Puma 8 × 3, jemalloc); " \
        "Rails on Pitchfork (Pitchfork 8 × 1, jemalloc); Roda (Puma 8 × 3)")
    end
  end

  describe "#token_saving_range" do
    it "gives the smaller and the bigger saving of the two tokenizers" do
      expect(helper.token_saving_range(BenchmarkReport.ruby_vs_python.tokens)).to eq("3% to 3.5%")
    end
  end
end
