require "rubocop"
require "rubocop/rspec/support"
require_relative "../../.rubocop/cops/no_comments"

describe RuboCop::Cop::SFRuby::NoComments, :config do
  include RuboCop::RSpec::ExpectOffense

  it "flags a comment on its own line" do
    expect_offense(<<~RUBY)
      # The next conference
      ^^^^^^^^^^^^^^^^^^^^^ Say it in code: a name, a method, a constant, or a spec. The why goes in the commit message or the docs (.claude/skills/self-documenting-code).
      Conference.upcoming
    RUBY
  end

  it "flags a comment after code" do
    expect_offense(<<~RUBY)
      SOLID_AFTER = 50 # px
                       ^^^^ Say it in code: a name, a method, a constant, or a spec. The why goes in the commit message or the docs (.claude/skills/self-documenting-code).
    RUBY
  end

  it "flags commented-out code" do
    expect_offense(<<~RUBY)
      # retry_on ActiveRecord::Deadlocked
      ^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^^ Say it in code: a name, a method, a constant, or a spec. The why goes in the commit message or the docs (.claude/skills/self-documenting-code).
    RUBY
  end

  it "accepts the comments that tools read" do
    expect_no_offenses(<<~RUBY)
      #!/usr/bin/env ruby
      # frozen_string_literal: true
      # @label Design System
      class Preview
        # @!group States
        def default; end # rubocop:disable Style/EmptyMethod
        # @!endgroup

        # @param name text
        def invite(name:)
          name
        end
      end
      pin "@hotwired/turbo", to: "@hotwired--turbo.js" # @8.0.23
    RUBY
  end

  it "flags a shebang below the first line" do
    expect_offense(<<~RUBY)
      puts 1
      #!/usr/bin/env ruby
      ^^^^^^^^^^^^^^^^^^^ Say it in code: a name, a method, a constant, or a spec. The why goes in the commit message or the docs (.claude/skills/self-documenting-code).
    RUBY
  end
end
