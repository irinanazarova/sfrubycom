module Posts
  class WrappedPreview < ApplicationViewComponentPreview
    self.default_preview_template = "posts/wrapped_preview/default"

    layout "lookbook/page_preview"

    BODY = <<~MD
      I opened the evening with something I keep coming back to: SF Ruby is where I have friends.

      ## Ruby was the cheapest language for an agent

      Sentry is adding tracing for [RubyLLM](https://github.com/crmne/ruby_llm). **Two things** made me happy:

      - the first one
      - the second one

      > Matz is nice, so we are nice.

      ```stats
      13% | cheaper on Ruby than on Go
      9 s | to run the Ruby test suite
      ```

      https://github.com/crmne/ruby_llm

      [Jono shows the results](https://youtu.be/8YZKBtf2a_w?t=3602)

      ![A photo from the conference](https://storage.googleapis.com/sfruby-photo-gallery/conf2025-film1/film1_01.jpg)
    MD

    def default = render_with(post: build_post(body: BODY, look: "wrapped"), repositories: {"crmne/ruby_llm" => build_repository})
  end
end
