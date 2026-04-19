require "rails_helper"

RSpec.describe NotificationJob, type: :job do
  let(:vacation_type) { create(:vacation_type) }
  let(:user) { create(:user) }
  let(:admin) { create(:user, :admin) }
  let(:request_record) do
    r = build(:time_off_request, user: user, time_off_type: vacation_type,
              start_date: Date.today + 7, end_date: Date.today + 9)
    r.save!(validate: false)
    r
  end

  it "enqueues to the default queue" do
    expect(NotificationJob.queue_name).to eq("default")
  end

  it "calls request_submitted mailer" do
    expect(TimeOffMailer).to receive(:request_submitted).with(request_record).and_call_original
    described_class.perform_now("request_submitted", request_record.id)
  end

  it "calls approved mailer" do
    expect(TimeOffMailer).to receive(:approved).with(request_record).and_call_original
    described_class.perform_now("approved", request_record.id)
  end

  it "calls denied mailer" do
    expect(TimeOffMailer).to receive(:denied).with(request_record).and_call_original
    described_class.perform_now("denied", request_record.id)
  end

  it "calls cancelled mailer" do
    expect(TimeOffMailer).to receive(:cancelled).with(request_record).and_call_original
    described_class.perform_now("cancelled", request_record.id)
  end

  it "calls admin_needed mailer" do
    admin
    expect(TimeOffMailer).to receive(:admin_needed).with(request_record).and_call_original
    described_class.perform_now("admin_needed", request_record.id)
  end

  it "calls manager_approved mailer" do
    expect(TimeOffMailer).to receive(:manager_approved).with(request_record).and_call_original
    described_class.perform_now("manager_approved", request_record.id)
  end
end
