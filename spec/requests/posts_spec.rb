require "rails_helper"

describe "/blog" do
  let(:body) { "Star [Spinel](https://github.com/matz/spinel).\n\nhttps://github.com/crmne/ruby_llm\n\nhttps://youtu.be/8YZKBtf2a_w\n\n```stats\n11 | meetups\n```\n\n![Us](https://photos.example.com/1.jpg)" }

  describe "GET /" do
    let(:request) { get "/blog" }

    it { is_expected.to have_http_status(:ok) }

    it "lists only published posts" do
      create(:post, title: "Out now")
      create(:post, :draft, title: "Not yet")

      is_expected.to have_http_status(:ok)
      expect(response.body).to include("Out now")
      expect(response.body).not_to include("Not yet")
    end

    it "lists no draft to an organizer either" do
      create(:post, :draft, title: "Not yet")
      sign_in(create(:user, :admin))

      is_expected.to have_http_status(:ok)
      expect(response.body).not_to include("Not yet")
    end

    context "N+1", :n_plus_one do
      populate { |n| create_list(:post, n) }

      specify { expect { get "/blog" }.to perform_constant_number_of_queries }
      specify("RSS") { expect { get "/blog/rss.xml" }.to perform_constant_number_of_queries }
      specify("Markdown") { expect { get "/blog.md" }.to perform_constant_number_of_queries }
    end
  end

  describe "GET /:slug" do
    let(:post_record) { create(:post, body:) }
    let(:request) { get "/blog/#{post_record.slug}" }

    it { is_expected.to have_http_status(:ok) }

    context "with the Wrapped look" do
      let(:post_record) { create(:post, look: "wrapped", body: "Hi\n\n## January\n\n#{body}") }

      it { is_expected.to have_http_status(:ok) }
    end

    it "shares the post's own image when it has one" do
      post_record.share_image.attach(io: Rails.root.join("spec/fixtures/images/pixel.jpeg").open, filename: "wrapped.jpeg")

      is_expected.to have_http_status(:ok)
      expect(response.body).to include("og:image").and include("wrapped.jpeg")
    end

    context "with a draft" do
      let(:post_record) { create(:post, :draft) }

      it { is_expected.to have_http_status(:not_found) }

      context "for an organizer", :signed_in do
        let(:user) { create(:user, admin: true) }

        it "is readable, and closed to search engines" do
          is_expected.to have_http_status(:ok)
          expect(response.body).to include("noindex")
        end
      end
    end

    context "N+1", :n_plus_one do
      populate do |n|
        names = create_list(:repository, n).map(&:full_name)
        videos = create_list(:video, n, :with_chapters)
        videos.each { |video| video.update!(youtube_id: "vid#{video.id.to_s.rjust(8, "0")}") }
        links = names.map { "https://github.com/#{it}" } + videos.map { "https://youtu.be/#{it.youtube_id}?t=70" }
        create(:post, slug: "notes-#{n}", body: links.join("\n\n"))
      end

      specify do
        expect { get "/blog/#{Post.last.slug}" }.to perform_constant_number_of_queries
      end
    end
  end

  describe "GET /:slug.md" do
    let(:post_record) { create(:post, title: "Ruby & friends", body:) }
    let(:request) { get "/blog/#{post_record.slug}.md" }

    it "is the text as written" do
      is_expected.to have_http_status(:ok)
      expect(response.media_type).to eq("text/markdown")
      expect(response.body).to include("# Ruby & friends", body)
    end
  end

  describe "GET /rss.xml" do
    let(:request) { get "/blog/rss.xml" }

    it "has the whole text of each published post" do
      create(:post, title: "Out now", body: "See the [jobs](/jobs).")
      create(:post, :draft)

      is_expected.to have_http_status(:ok)
      item = Nokogiri::XML(response.body).remove_namespaces!.xpath("//item").sole
      expect(item.at("title").text).to eq("Out now")
      expect(item.at("encoded").text).to include('href="http://localhost:3000/jobs"')
    end
  end
end
