require "rails_helper"

describe CheckIn::LumaImport do
  subject(:import) { described_class.new(client:).call(event, at:) }

  let_it_be(:event, reload: true) { create(:event) }

  let(:at) { Time.zone.local(2026, 12, 22, 12) }
  let(:client) { instance_double(Luma::Client) }
  let(:guests) do
    [
      {"user_email" => "Ada@example.com", "event_tickets" => [{"checked_in_at" => "2026-02-27T03:00:00Z"}, {"checked_in_at" => "2026-02-27T02:30:00Z"}]},
      {"user_email" => "grace@example.com", "event_tickets" => [{"checked_in_at" => nil}]},
      {"user_email" => nil, "event_tickets" => [{"checked_in_at" => "2026-02-27T03:00:00Z"}]}
    ]
  end

  before { allow(client).to receive(:guests).with(event.luma_id).and_return(guests) }

  it "keeps the first check-in of each guest who showed up" do
    import

    expect(event.check_ins.sole).to have_attributes(email_digest: CheckIn.digest("ada@example.com"), checked_in_at: Time.utc(2026, 2, 27, 2, 30))
    expect(event).to have_attributes(check_ins_attempted_at: at, check_ins_imported_at: at)
  end

  it "replaces the check-ins of an earlier import" do
    create(:check_in, gathering: event, email: "removed@example.com")

    import

    expect(event.check_ins.reload.pluck(:email_digest)).to eq([CheckIn.digest("ada@example.com")])
  end

  it "keeps the check-ins when Luma returns none" do
    check_in = create(:check_in, gathering: event)
    guests.clear

    import

    expect(event.check_ins.reload).to contain_exactly(check_in)
  end

  it "reads two spellings of an address as one guest" do
    guests << {"user_email" => "ada@example.com", "event_tickets" => [{"checked_in_at" => "2026-02-27T04:00:00Z"}]}

    import

    expect(event.check_ins.sole.checked_in_at).to eq(Time.utc(2026, 2, 27, 2, 30))
  end

  it "changes nothing when a page fails" do
    check_in = create(:check_in, gathering: event)
    allow(client).to receive(:guests).and_raise(Luma::Client::Error)

    expect { import }.to raise_error(Luma::Client::Error)
    expect(event.reload).to have_attributes(check_ins: [check_in], check_ins_attempted_at: nil, check_ins_imported_at: nil)
  end
end
