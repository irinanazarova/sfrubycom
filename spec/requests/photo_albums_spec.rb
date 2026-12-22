require "rails_helper"

describe "/photos" do
  describe "GET /" do
    let(:request) { get "/photos" }

    it { is_expected.to have_http_status(:ok) }

    context "with albums" do
      before do
        create(:photo_album, featured: true, author: "Bruno Bornsztein")
        create(:photo_album, description: nil)
      end

      it { is_expected.to have_http_status(:ok) }
    end

    context "N+1", :n_plus_one do
      populate do |n|
        create_list(:photo_album, n)
      end

      specify do
        expect { get "/photos" }.to perform_constant_number_of_queries
      end
    end
  end
end
