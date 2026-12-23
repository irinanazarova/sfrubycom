require "rails_helper"

describe "/blog_subscriptions" do
  describe "POST /" do
    let(:form_params) { {email: "Ada@example.com "} }
    let(:request) { post "/blog_subscriptions", params: {blog_subscription: form_params} }

    it "asks the address to confirm and keeps no record of it yet" do
      expect { request }.to have_enqueued_mail(BlogSubscriptionMailer, :confirmation).with(params: {email: "ada@example.com"}, args: [])
        .and not_change(BlogSubscription, :count)
      is_expected.to have_http_status(:ok)
    end

    it "says the same to an address on the list, and sends it nothing" do
      request
      first_answer = response.body
      create(:blog_subscription, email: "ada@example.com")

      expect { post "/blog_subscriptions", params: {blog_subscription: form_params} }.not_to have_enqueued_mail
      expect(response.body).to eq(first_answer)
    end

    specify "with a mistyped email" do
      form_params[:email] = "ada@"

      expect { request }.not_to have_enqueued_mail
      is_expected.to have_http_status(:unprocessable_content)
    end

    it "stops after a few emails to one address" do
      counting_store = ActiveSupport::Cache::MemoryStore.new
      allow(BlogSubscriptionsController.cache_store).to receive(:increment) { |*args, **options| counting_store.increment(*args, **options) }
      EmailLimited::MAX_PER_ADDRESS_PER_HOUR.times { post "/blog_subscriptions", params: {blog_subscription: {email: "ada@example.com"}} }

      expect { request }.not_to have_enqueued_mail
      is_expected.to have_http_status(:too_many_requests)
    end

    context "with a signed-in person", :signed_in do
      it "subscribes their own address at once" do
        form_params[:email] = user.email

        expect { request }.to change(BlogSubscription.where(email: user.email), :count).by(1)
        expect(response.body).to include("You are on the list")
      end

      it "still asks another address to confirm" do
        expect { request }.to have_enqueued_mail(BlogSubscriptionMailer, :confirmation).and not_change(BlogSubscription, :count)
      end
    end
  end
end

describe "/blog_confirmations/:token" do
  let(:token) { BlogSubscription::ConfirmationToken.generate("ada@example.com") }

  it "changes nothing on GET, since mail scanners open links" do
    expect { get blog_confirmation_path(token) }.not_to change(BlogSubscription, :count)
    expect(response).to have_http_status(:ok)
  end

  it "subscribes the address once, however many times it is confirmed" do
    expect { 2.times { patch blog_confirmation_path(token) } }.to change(BlogSubscription.where(email: "ada@example.com"), :count).by(1)
    expect(response).to redirect_to("/blog")
  end

  it "refuses a damaged link, an old one and a sign-in link" do
    old_token = token
    travel BlogSubscription::CONFIRMATION_TTL + 1.minute

    ["damaged", old_token, Auth::MagicLink.generate_for(create(:user))].each do |refused_token|
      expect { patch blog_confirmation_path(refused_token) }.not_to change(BlogSubscription, :count)
      expect(response).to redirect_to("/blog")
    end
  end
end

describe "/blog_subscriptions/:token/unsubscription" do
  let!(:subscription) { create(:blog_subscription) }
  let(:path) { blog_subscription_unsubscription_path(BlogSubscription::UnsubscriptionToken.generate(subscription.email)) }

  it "changes nothing on GET" do
    expect { get path }.not_to change(BlogSubscription, :count)
    expect(response).to have_http_status(:ok)
  end

  it "deletes the address, and answers the same the second time" do
    unsubscription_path = path

    expect { 2.times { post unsubscription_path, params: {"List-Unsubscribe" => "One-Click"} } }.to change(BlogSubscription, :count).by(-1)
    expect(response).to have_http_status(:ok)
  end

  it "keeps the personal link from Plausible, here and as the referrer of the next page" do
    AppConfig.with(plausible_domain: "sfruby.com") do
      host! AppConfig.canonical_host
      get "/blog"
      expect(response.body).to include("plausible.io")

      get path
      expect(response.body).not_to include("plausible.io")
      expect(response.body).to include('name="referrer" content="strict-origin"')
    end
  end

  it "also works from an email of an earlier subscription" do
    old_path = path
    subscription.destroy!
    create(:blog_subscription, email: subscription.email)

    expect { post old_path }.to change(BlogSubscription, :count).by(-1)
  end

  it "refuses a damaged link and a confirmation link" do
    ["damaged", BlogSubscription::ConfirmationToken.generate(subscription.email)].each do |refused_token|
      expect { post blog_subscription_unsubscription_path(refused_token) }.not_to change(BlogSubscription, :count)
      expect(response).to have_http_status(:not_found)
    end
  end
end
