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

  let(:hosts) { [{"email" => "Linus@example.com"}, {"email" => "linus@example.com"}, {"email" => ""}] }

  before { allow(client).to receive_messages(guests:, hosts:) }

  it "keeps the first check-in of each guest who showed up" do
    import

    expect(event.check_ins.sole).to have_attributes(email_digest: EmailMatchable.digest("ada@example.com"), checked_in_at: Time.utc(2026, 2, 27, 2, 30))
    expect(event).to have_attributes(check_ins_attempted_at: at, check_ins_imported_at: at)
  end

  it "replaces the check-ins of an earlier import" do
    create(:check_in, gathering: event, email: "removed@example.com")

    import

    expect(event.check_ins.reload.pluck(:email_digest)).to eq([EmailMatchable.digest("ada@example.com")])
  end

  it "keeps the check-ins when Luma returns none" do
    check_in = create(:check_in, gathering: event)
    guests.clear

    import

    expect(event.check_ins.reload).to contain_exactly(check_in)
  end

  it "keeps each host of the gathering once, in place of the ones of an earlier import" do
    create(:hosting, gathering: event, email: "former-host@example.com")

    import

    expect(client).to have_received(:hosts).with(event.luma_id)
    expect(event.hostings.reload.pluck(:email_digest)).to eq([EmailMatchable.digest("linus@example.com")])
  end

  it "keeps the hosts when Luma returns none" do
    hosting = create(:hosting, gathering: event)
    hosts.clear

    import

    expect(event.hostings.reload).to contain_exactly(hosting)
  end

  it "reads two spellings of an address as one guest" do
    guests << {"user_email" => "ada@example.com", "event_tickets" => [{"checked_in_at" => "2026-02-27T04:00:00Z"}]}

    import

    expect(event.check_ins.sole.checked_in_at).to eq(Time.utc(2026, 2, 27, 2, 30))
  end

  it "changes nothing when an answer fails" do
    check_in = create(:check_in, gathering: event)
    allow(client).to receive(:hosts).and_raise(Luma::Client::Error)

    expect { import }.to raise_error(Luma::Client::Error)
    expect(event.reload).to have_attributes(check_ins: [check_in], check_ins_attempted_at: nil, check_ins_imported_at: nil)
  end
end
