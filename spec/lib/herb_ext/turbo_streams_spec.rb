require "rails_helper"

describe HerbExt::TurboStreams do
  let(:builder) { Turbo::Streams::TagBuilder.new(ApplicationController.new.view_context) }

  describe "#herb_state" do
    specify do
      expect(builder.herb_state("chip", reaction_count: 3))
        .to include(%(action="herb_state"), %(target="chip"), %(values="{&quot;reaction_count&quot;:3}"))
    end

    specify "with a record" do
      user = build_stubbed(:user)

      expect(builder.herb_state(user, open: true)).to include(%(target="user_#{user.id}"))
    end
  end

  describe "#herb_state_all" do
    specify do
      expect(builder.herb_state_all(".chip", reaction_count: 0)).to include(%(targets=".chip"), %(values="{&quot;reaction_count&quot;:0}"))
    end
  end
end
