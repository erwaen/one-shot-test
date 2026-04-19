require "rails_helper"

RSpec.describe ApprovalService, type: :service do
  let(:vacation_type) { create(:vacation_type) }
  let(:admin) { create(:user, :admin) }
  let(:manager) { create(:user, :manager) }
  let(:employee) { create(:user, role: :employee, manager: manager) }

  describe ".call — self-approval" do
    it "returns failure when approver is the request owner" do
      request = create(:time_off_request, user: employee, time_off_type: vacation_type)
      result = ApprovalService.call(time_off_request: request, approver: employee)
      expect(result[:success]).to be false
      expect(result[:errors].first).to include("cannot approve your own request")
    end
  end

  describe ".call — short request (≤ 5 business days)" do
    let(:short_request) do
      create(:time_off_request, user: employee, time_off_type: vacation_type,
             start_date: Date.today + 7, end_date: Date.today + 9)
    end

    before { short_request.update_column(:business_days, 3) }

    it "manager approves → request becomes approved" do
      result = ApprovalService.call(time_off_request: short_request, approver: manager)
      expect(result[:success]).to be true
      expect(short_request.reload.status).to eq("approved")
    end

    it "creates an approval record with manager step" do
      expect {
        ApprovalService.call(time_off_request: short_request, approver: manager)
      }.to change(Approval, :count).by(1)
      expect(Approval.last.step).to eq("manager")
    end

    it "admin can also approve short requests" do
      result = ApprovalService.call(time_off_request: short_request, approver: admin)
      expect(result[:success]).to be true
    end

    it "fails when manager is not direct report's manager" do
      other_manager = create(:user, :manager)
      result = ApprovalService.call(time_off_request: short_request, approver: other_manager)
      expect(result[:success]).to be false
    end

    it "enqueues a notification job on success" do
      expect {
        ApprovalService.call(time_off_request: short_request, approver: manager)
      }.to have_enqueued_job(NotificationJob).with("approved", short_request.id)
    end
  end

  describe ".call — long request (> 5 business days), two-step" do
    let(:long_request) do
      r = build(:time_off_request, user: employee, time_off_type: vacation_type,
                start_date: Date.today + 7, end_date: Date.today + 20)
      r.save!(validate: false)
      r.update_column(:business_days, 10)
      r
    end

    it "manager approves → status becomes manager_approved" do
      result = ApprovalService.call(time_off_request: long_request, approver: manager)
      expect(result[:success]).to be true
      expect(long_request.reload.status).to eq("manager_approved")
    end

    it "admin then approves → status becomes approved" do
      long_request.update_column(:status, 3) # manager_approved
      result = ApprovalService.call(time_off_request: long_request, approver: admin)
      expect(result[:success]).to be true
      expect(long_request.reload.status).to eq("approved")
    end

    it "non-admin cannot do final approval" do
      long_request.update_column(:status, 3) # manager_approved
      result = ApprovalService.call(time_off_request: long_request, approver: manager)
      expect(result[:success]).to be false
      expect(result[:errors].first).to include("Only an admin")
    end
  end

  describe ".call — manager on vacation escalation" do
    let(:long_request) do
      r = build(:time_off_request, user: employee, time_off_type: vacation_type,
                start_date: Date.today + 7, end_date: Date.today + 20)
      r.save!(validate: false)
      r.update_column(:business_days, 10)
      r
    end

    before do
      # Manager has approved vacation during the same dates
      mgr_req = build(:time_off_request, user: manager, time_off_type: vacation_type,
                      start_date: Date.today + 7, end_date: Date.today + 15, status: :approved)
      mgr_req.save!(validate: false)
    end

    it "escalates to admin when manager is on vacation" do
      result = ApprovalService.call(time_off_request: long_request, approver: admin)
      expect(result[:success]).to be true
      expect(long_request.reload.status).to eq("approved")
      approval = Approval.last
      expect(approval.notes).to include("escalated to admin")
    end

    it "non-admin gets error when manager is on vacation" do
      result = ApprovalService.call(time_off_request: long_request, approver: manager)
      expect(result[:success]).to be false
      expect(result[:errors].first).to include("Manager is on vacation")
    end
  end
end
