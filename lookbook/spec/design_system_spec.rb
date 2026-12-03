require "rails_helper"

describe DesignSystem do
  subject(:design_system) { described_class.new }

  let(:pages) { design_system.metadata.keys }
  let(:class_tokens) { design_system.text_roles.flat_map(&:tokens) }

  describe "#primitive_uses" do
    specify "global stylesheets use the primitives only in tokens.css" do
      expect(design_system.primitive_uses).to be_empty
    end
  end

  describe "#groups" do
    specify "config/design_system.yml lists every token of tokens.css once" do
      listed = design_system.listed_token_names

      expect(listed.tally.select { |_, count| count > 1 }.keys).to be_empty
      expect(design_system.token_names - listed - class_tokens).to be_empty
      expect(listed - design_system.token_names).to be_empty
    end

    specify "each token has a purpose, except the scales" do
      missing = pages.flat_map { design_system.groups(it) }.reject(&:primitives).flat_map(&:tokens).select { it.purpose.blank? }

      expect(missing.map(&:name)).to be_empty
    end

    specify "each spacing role is a step of the scale" do
      roles = design_system.groups("spacing").select { it.key.in?(%w[gap padding indent offset overlap]) }.flat_map(&:tokens)

      expect(roles.reject { it.step&.match?(/\A--space-\d+(-5)?\z/) }.map(&:name)).to be_empty
    end
  end

  describe "#text_roles" do
    specify "config/design_system.yml describes each class, and only the classes" do
      expect(design_system.text_roles.map(&:name)).to match_array(design_system.metadata.dig("typography", "classes").keys.map { "text-#{it}" })
    end

    specify "each class reads only the tokens of its role" do
      foreign = design_system.text_roles.flat_map do |role|
        role.tokens.reject { it.start_with?("--font-#{role.name.delete_prefix("text-")}-") }.map { "#{role.name}: #{it}" }
      end

      expect(foreign).to be_empty
    end

    specify "the tokens of each class exist" do
      expect(class_tokens - design_system.token_names).to be_empty
    end
  end
end
