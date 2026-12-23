require "rails_helper"

describe "/admin/product", :signed_in do
  describe "GET /" do
    let(:request) { get "/admin/product" }

    it { is_expected.to have_http_status(:not_found) }

    context "as an organizer" do
      let(:user) { create(:user, :admin) }

      it { is_expected.to have_http_status(:ok) }

      context "N+1", :n_plus_one do
        populate { |n| create_list(:feedback, n, theme: create(:feedback_theme)) }

        specify { expect { get "/admin/product" }.to perform_constant_number_of_queries }
      end
    end
  end
end
