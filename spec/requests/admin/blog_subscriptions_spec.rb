require "rails_helper"

describe "/admin/resources/blog_subscriptions", :signed_in do
  let(:user) { create(:user, :admin) }

  it "adds nobody by hand, since only the owner of an address can ask for the emails" do
    expect { post "/admin/resources/blog_subscriptions", params: {blog_subscription: {email: "ada@example.com"}} }.not_to change(BlogSubscription, :count)
    expect(response).to have_http_status(:forbidden)
  end

  it "changes no address" do
    subscription = create(:blog_subscription)

    expect { patch "/admin/resources/blog_subscriptions/#{subscription.id}", params: {blog_subscription: {email: "ada@example.com"}} }.not_to change { subscription.reload.email }
    expect(response).to have_http_status(:forbidden)
  end

  it "shows the list" do
    create(:blog_subscription, email: "ada@example.com")
    get "/admin/resources/blog_subscriptions"

    expect(response.body).to include("ada@example.com")
  end

  it "keeps the mark of a post that was emailed" do
    blog_post = create(:post, emailed_at: 1.day.ago)
    patch "/admin/resources/posts/#{blog_post.slug}", params: {post: {title: "New title", emailed_at: ""}}

    expect(blog_post.reload).to have_attributes(title: "New title", emailed_at: be_present)
  end
end
