require "rails_helper"

describe BenchmarkReport do
  subject(:report) { described_class.ruby_vs_python }

  describe "#small_program_wins" do
    it { expect(report.small_program_wins).to eq(13) }
  end

  describe "#small_program_median_speedup" do
    let(:attributes) { YAML.load_file(Rails.root.join("config/ruby_vs_python.yml"), symbolize_names: true, permitted_classes: [Date]) }

    it "averages the two middle speedups of an even count" do
      expect(report.small_program_median_speedup).to be_within(0.001).of(4.015)
    end

    it "takes the middle speedup of an odd count" do
      small_programs = [[10.0, 20.0], [10.0, 30.0], [10.0, 90.0]].map { |ruby_ms, python_ms| {name: "Run", ruby_ms:, python_ms:, ruby_yjit_ms: ruby_ms} }

      expect(described_class.new(**attributes, small_programs:).small_program_median_speedup).to eq(3)
    end
  end

  describe "#small_program_losses" do
    it "is Mandelbrot alone, the one program whose loss the pages explain" do
      expect(report.small_program_losses.map(&:name)).to eq(["Mandelbrot"])
    end
  end

  describe BenchmarkReport::Framework do
    describe "#versioned_name" do
      it "names a framework with its version when the data has one" do
        expect(described_class.new(key: "fastapi", name: "FastAPI", server: "Uvicorn", version: "0.170.1").versioned_name).to eq("FastAPI 0.170.1")
        expect(described_class.new(key: "roda", name: "Roda", server: "Puma").versioned_name).to eq("Roda")
      end
    end
  end

  describe BenchmarkReport::SmallProgram do
    let(:program) { described_class.new(name: "Bounce", ruby_ms: 20.0, python_ms: 120.0, ruby_yjit_ms: 30.0) }

    it "takes Ruby's speedup from the milliseconds of one run" do
      expect(program.ruby_speedup).to eq(6)
      expect(program.python_speedup).to eq(1.0 / 6)
      expect(program.outcome).to eq(:ruby_faster)
    end

    it "compares the YJIT run with the same CPython time" do
      expect(program.yjit_comparison.ruby_speedup).to eq(4)
    end
  end

  describe "#small_programs_fastest_first" do
    it "orders the programs from the biggest Ruby speedup down" do
      expect(report.small_programs_fastest_first.map(&:ruby_speedup)).to eq(report.small_programs.map(&:ruby_speedup).sort.reverse)
    end
  end

  describe BenchmarkReport::Frameworks do
    subject(:frameworks) { BenchmarkReport.ruby_vs_python.frameworks }

    let(:pitchfork) { frameworks.rails_on_pitchfork }
    let(:roda) { frameworks.roda }

    describe "#rows_measured_with_fastapi" do
      it "leaves out a row measured on another machine, which has only its ratios" do
        expect(frameworks.rows_measured_with_fastapi.map(&:key)).to eq(%w[fastapi rails_shipped rails_pitchfork])
      end
    end

    describe "#duel" do
      it "is FastAPI, then Rails as shipped" do
        expect(frameworks.duel.map(&:key)).to eq(%w[fastapi rails_shipped])
      end
    end

    describe "#other_machines_requests_ratio" do
      it "averages the ratios of the two other machines" do
        expect(frameworks.other_machines_requests_ratio).to be_within(0.001).of(1.19)
      end
    end

    describe "#framework" do
      it "finds a row by its key, apart from the label that the page shows" do
        expect(frameworks.framework("rails_shipped")).to have_attributes(name: "Rails", note: "as shipped")
        expect(frameworks.rails_on_pitchfork).to have_attributes(name: "Rails", server: a_string_starting_with("Pitchfork"))
      end

      it "raises for a key that no row has, so a renamed row fails the build" do
        expect { frameworks.framework("rails_tuned") }.to raise_error(KeyError)
      end
    end

    describe "#requests_ratio" do
      it "divides by FastAPI's requests, or takes the measured ratio of a row without its own count" do
        expect(frameworks.requests_ratio(pitchfork)).to be_within(0.001).of(1.492)
        expect(frameworks.requests_ratio(roda)).to eq(3.7)
      end
    end

    describe "#memory_ratio" do
      it "divides by FastAPI's memory, or takes the measured ratio of a row without its own memory" do
        expect(frameworks.memory_ratio(pitchfork)).to be_within(0.001).of(0.689)
        expect(frameworks.memory_ratio(roda)).to eq(0.66)
      end
    end
  end

  describe BenchmarkReport::Comparison do
    describe "#python_speedup" do
      it { expect(described_class.new(name: "Mandelbrot", ruby_speedup: 0.5).python_speedup).to eq(2) }
    end

    describe "#outcome" do
      it "counts a speedup within the tie margin either way as a tie" do
        expect([0.94, 0.95, 1.05, 1.06].map { described_class.new(name: "Run", ruby_speedup: it).outcome }).to eq([:python_faster, :tie, :tie, :ruby_faster])
      end
    end
  end

  describe "#yjit_small_program_median_speedup" do
    it "takes the median of the YJIT runs against the same CPython times" do
      expect(report.yjit_small_program_median_speedup).to be_within(0.01).of(2.76)
    end
  end

  describe "#yjit_small_program_wins" do
    it { expect(report.yjit_small_program_wins).to eq(13) }
  end

  describe BenchmarkReport::Tokens do
    subject(:tokens) { described_class.new(tokenizers: "o200k and cl100k", ported_ratios: [0.97, 0.965], rosetta_tasks_count: 1214, rosetta_ratio: 0.769) }

    it "turns the token ratios of Ruby to Python into savings, the smaller first" do
      expect(tokens.ported_savings).to match([be_within(0.0001).of(0.03), be_within(0.0001).of(0.035)])
      expect(tokens.rosetta_saving).to be_within(0.0001).of(0.231)
    end
  end
end
