require "rails_helper"

RSpec.describe "Approvals", type: :request do
  let(:vacation_type) { create(:vacation_type) }
  let(:admin) { create(:user, :admin) }
  let(:manager) { create(:user, :manager) }
  let(:employee) { create(:user, role: :employee, manager: manager) }
  let(:other_employee) { create(:user, role: :employee) }

  let(:short_request) do
    r = build(:time_off_request, user: employee, time_off_type: vacation_type,
              start_date: Date.today + 7, end_date: Date.today + 9)
    r.save!(validate: false)
    r.update_column(:business_days, 3)
    r
  end

  describe "POST /approvals" do
    context "as manager (direct report)" do
      it "approves the request" do
        sign_in manager
        post approvals_path, params: { time_off_request_id: short_request.id, step: "manager" }
        expect(response).to redirect_to(short_request)
        follow_redirect!
        expect(response.body).to include("Approval recorded")
      end
    end

    context "as admin" do
      it "approves the request" do
        sign_in admin
        post approvals_path, params: { time_off_request_id: short_request.id, step: "manager" }
        expect(response).to redirect_to(short_request)
      end
    end

    context "as employee (self-approval)" do
      it "redirects with error when trying to self-approve" do
        sign_in employee
        post approvals_path, params: { time_off_request_id: short_request.id }
        expect(response).to redirect_to(root_path)
      end
    end

    context "as other employee" do
      it "redirects with authorization error" do
        sign_in other_employee
        post approvals_path, params: { time_off_request_id: short_request.id }
        expect(response).to redirect_to(root_path)
      end
    end
  end
end
