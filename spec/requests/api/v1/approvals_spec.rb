require "rails_helper"

RSpec.describe "Api::V1::Approvals", type: :request do
  let(:vacation_type) { create(:vacation_type) }
  let(:admin) { create(:user, :admin) }
  let(:manager) { create(:user, :manager) }
  let(:employee) { create(:user, role: :employee, manager: manager) }
  let(:admin_headers) do
    credentials = Base64.strict_encode64("#{admin.email}:password123")
    { "Authorization" => "Basic #{credentials}", "Content-Type" => "application/json" }
  end

  describe "POST /api/v1/approvals" do
    let(:request_record) do
      r = build(:time_off_request, user: employee, time_off_type: vacation_type,
                start_date: Date.today + 7, end_date: Date.today + 9)
      r.save!(validate: false)
      r.update_column(:business_days, 3)
      r
    end

    it "admin can approve a request" do
      post "/api/v1/approvals",
           params: { time_off_request_id: request_record.id }.to_json,
           headers: admin_headers
      expect(response).to have_http_status(:created)
    end

    it "returns 403 when employee tries to approve" do
      credentials = Base64.strict_encode64("#{employee.email}:password123")
      post "/api/v1/approvals",
           params: { time_off_request_id: request_record.id }.to_json,
           headers: { "Authorization" => "Basic #{credentials}", "Content-Type" => "application/json" }
      expect(response).to have_http_status(:forbidden)
    end
  end
end
