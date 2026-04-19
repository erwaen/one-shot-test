require "rails_helper"

RSpec.describe TimeOffMailer, type: :mailer do
  let(:vacation_type) { create(:vacation_type) }
  let(:user) { create(:user, email: "test@example.com", first_name: "John", last_name: "Doe") }
  let(:request_record) do
    r = build(:time_off_request, user: user, time_off_type: vacation_type,
              start_date: Date.today + 7, end_date: Date.today + 9)
    r.save!(validate: false)
    r
  end

  describe "#request_submitted" do
    let(:mail) { TimeOffMailer.request_submitted(request_record) }

    it "renders the subject" do
      expect(mail.subject).to eq("Time-off request submitted")
    end

    it "renders the receiver email" do
      expect(mail.to).to include(user.email)
    end

    it "renders the body" do
      expect(mail.body.encoded).to include("John Doe")
    end
  end

  describe "#approved" do
    let(:mail) { TimeOffMailer.approved(request_record) }

    it "renders the subject" do
      expect(mail.subject).to eq("Time-off request approved")
    end

    it "sends to the user" do
      expect(mail.to).to include(user.email)
    end
  end

  describe "#denied" do
    let(:mail) { TimeOffMailer.denied(request_record) }

    it "renders the subject" do
      expect(mail.subject).to eq("Time-off request denied")
    end
  end

  describe "#cancelled" do
    let(:mail) { TimeOffMailer.cancelled(request_record) }

    it "renders the subject" do
      expect(mail.subject).to eq("Time-off request cancelled")
    end
  end

  describe "#admin_needed" do
    let(:admin) { create(:user, :admin) }
    let(:mail) { TimeOffMailer.admin_needed(request_record) }

    before { admin }

    it "renders the subject" do
      expect(mail.subject).to eq("Admin approval needed for time-off request")
    end

    it "sends to all admins" do
      expect(mail.to).to include(admin.email)
    end
  end

  describe "#manager_approved" do
    let(:mail) { TimeOffMailer.manager_approved(request_record) }

    it "renders the subject" do
      expect(mail.subject).to include("manager")
    end
  end
end
