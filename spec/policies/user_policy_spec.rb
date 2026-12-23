require "rails_helper"

describe UserPolicy, type: :policy do
  let(:user) { build_stubbed(:user, :admin) }
  let(:record) { build_stubbed(:user) }
  let(:context) { {user:} }

  describe_rule :impersonate? do
    succeed "for an admin"

    failed "when the person is an admin" do
      let(:record) { build_stubbed(:user, :admin) }
    end

    failed "for a person who is no admin" do
      let(:user) { build_stubbed(:user) }
    end
  end
end
