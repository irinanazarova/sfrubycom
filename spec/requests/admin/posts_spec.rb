require "rails_helper"

describe "/admin/resources/posts" do
  describe "PATCH /:slug", :signed_in do
    let(:user) { create(:user, :admin) }
    let(:blog_post) { create(:post, :draft) }
    let(:form_params) { {body: "https://github.com/matz/spinel"} }
    let(:request) { patch "/admin/resources/posts/#{blog_post.slug}", params: {post: form_params} }

    it "reads the star counts of the repositories after a save" do
      expect { request }.to have_enqueued_job(RepositoriesSyncJob)
      expect(blog_post.reload.body).to eq("https://github.com/matz/spinel")
    end

    it "reads nothing when the post is not saved" do
      form_params[:title] = ""

      expect { request }.not_to have_enqueued_job(RepositoriesSyncJob)
    end
  end
end

describe "/admin/markdown" do
  describe "POST /markdown_previews" do
    let(:request) { post "/admin/markdown/markdown_previews", params: {body: "**Hi**", element_id: "x"}, as: :turbo_stream }

    it "asks guests to sign in" do
      is_expected.to redirect_to("/auth/sign_in")
    end

    it "is not found for regular users", :signed_in do
      is_expected.to have_http_status(:not_found)
    end

    context "when admin", :signed_in do
      let(:user) { create(:user, :admin) }

      it { is_expected.to have_http_status(:ok) }
    end
  end
end
