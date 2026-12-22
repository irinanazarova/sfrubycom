require "rails_helper"

describe CheckInsImportJob do
  subject(:perform) { described_class.perform_now }

  let(:import) { instance_double(CheckIn::LumaImport) }
  let!(:first_event) { create(:event, check_ins_attempted_at: 3.days.ago) }
  let!(:second_event) { create(:event, check_ins_attempted_at: 2.days.ago) }

  around { |example| LumaConfig.with(api_key: "key", calendar_id: "cal-1", &example) }

  before { allow(CheckIn::LumaImport).to receive(:new).and_return(import) }

  it "goes on after a gathering that Luma cannot read" do
    allow(import).to receive(:call).with(first_event).and_raise(Net::ReadTimeout)
    allow(import).to receive(:call).with(second_event)

    perform

    expect(import).to have_received(:call).with(second_event)
    expect(first_event.reload.check_ins_attempted_at).to be_within(1.minute).of(Time.current)
  end

  it "stops when Luma asks to slow down" do
    allow(import).to receive(:call).and_raise(Luma::Client::RateLimited)

    perform

    expect(import).to have_received(:call).once
    expect(first_event.reload.check_ins_attempted_at).to be < 1.day.ago
  end
end
