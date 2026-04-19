require "rails_helper"

RSpec.describe "TimeOffRequests", type: :request do
  let(:vacation_type) { create(:vacation_type) }
  let(:admin) { create(:user, :admin) }
  let(:manager) { create(:user, :manager) }
  let(:employee) { create(:user, role: :employee, manager: manager) }
  let(:other_employee) { create(:user, role: :employee) }

  describe "GET /time_off_requests" do
    context "as employee" do
      it "shows only own requests" do
        sign_in employee
        own_request = create(:time_off_request, user: employee, time_off_type: vacation_type)
        other_request = create(:time_off_request, user: other_employee, time_off_type: vacation_type)
        get time_off_requests_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include(own_request.id.to_s)
        expect(response.body).not_to include("<!-- #{other_request.id} -->")
      end
    end

    context "as admin" do
      it "shows all requests" do
        sign_in admin
        req1 = create(:time_off_request, user: employee, time_off_type: vacation_type)
        get time_off_requests_path
        expect(response).to have_http_status(:ok)
        expect(response.body).to include(req1.id.to_s)
      end
    end

    context "unauthenticated" do
      it "redirects to sign in" do
        get time_off_requests_path
        expect(response).to redirect_to(new_user_session_path)
      end
    end
  end

  describe "GET /time_off_requests/:id" do
    let(:request_record) { create(:time_off_request, user: employee, time_off_type: vacation_type) }

    it "employee can view own request" do
      sign_in employee
      get time_off_request_path(request_record)
      expect(response).to have_http_status(:ok)
    end

    it "admin can view any request" do
      sign_in admin
      get time_off_request_path(request_record)
      expect(response).to have_http_status(:ok)
    end

    it "other employee cannot view request" do
      sign_in other_employee
      get time_off_request_path(request_record)
      expect(response).to redirect_to(root_path)
    end
  end

  describe "GET /time_off_requests/new" do
    it "employee can access new form" do
      sign_in employee
      get new_time_off_request_path
      expect(response).to have_http_status(:ok)
    end
  end

  describe "POST /time_off_requests" do
    let(:valid_params) do
      {
        time_off_request: {
          time_off_type_id: vacation_type.id,
          start_date: Date.today + 7,
          end_date: Date.today + 9,
          notes: "Test"
        }
      }
    end

    it "creates a request for employee" do
      sign_in employee
      expect {
        post time_off_requests_path, params: valid_params
      }.to change(TimeOffRequest, :count).by(1)
      expect(response).to redirect_to(TimeOffRequest.last)
    end

    it "enqueues notification job on create" do
      sign_in employee
      expect {
        post time_off_requests_path, params: valid_params
      }.to have_enqueued_job(NotificationJob)
    end

    it "renders new with errors for invalid params" do
      sign_in employee
      post time_off_requests_path, params: { time_off_request: { start_date: Date.today - 1 } }
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /time_off_requests/:id" do
    let(:request_record) do
      create(:time_off_request, user: employee, time_off_type: vacation_type, status: :pending)
    end

    it "employee can update own pending request" do
      sign_in employee
      patch time_off_request_path(request_record),
            params: { time_off_request: { notes: "Updated notes" } }
      expect(response).to redirect_to(request_record)
    end

    it "other employee cannot update request" do
      sign_in other_employee
      patch time_off_request_path(request_record),
            params: { time_off_request: { notes: "Hack" } }
      expect(response).to redirect_to(root_path)
    end
  end

  describe "DELETE /time_off_requests/:id" do
    let(:request_record) { create(:time_off_request, user: employee, time_off_type: vacation_type) }

    it "admin can delete a request" do
      sign_in admin
      request_record
      expect {
        delete time_off_request_path(request_record)
      }.to change(TimeOffRequest, :count).by(-1)
    end

    it "employee cannot delete a request" do
      sign_in employee
      request_record
      delete time_off_request_path(request_record)
      expect(response).to redirect_to(root_path)
    end
  end

  describe "POST /time_off_requests/:id/approve" do
    let(:request_record) do
      r = build(:time_off_request, user: employee, time_off_type: vacation_type,
                start_date: Date.today + 7, end_date: Date.today + 9)
      r.save!(validate: false)
      r.update_column(:business_days, 3)
      r
    end

    it "manager can approve direct report's request" do
      sign_in manager
      post approve_time_off_request_path(request_record)
      expect(response).to redirect_to(request_record)
    end

    it "employee cannot approve a request" do
      sign_in employee
      post approve_time_off_request_path(request_record)
      expect(response).to redirect_to(root_path)
    end
  end

  describe "POST /time_off_requests/:id/deny" do
    let(:request_record) do
      create(:time_off_request, user: employee, time_off_type: vacation_type)
    end

    it "manager can deny direct report's request" do
      sign_in manager
      post deny_time_off_request_path(request_record)
      expect(response).to redirect_to(request_record)
      expect(request_record.reload.status).to eq("denied")
    end

    it "employee cannot deny a request" do
      sign_in employee
      post deny_time_off_request_path(request_record)
      expect(response).to redirect_to(root_path)
    end
  end

  describe "POST /time_off_requests/:id/cancel" do
    let(:request_record) do
      create(:time_off_request, user: employee, time_off_type: vacation_type, status: :pending)
    end

    it "employee can cancel own pending request" do
      sign_in employee
      post cancel_time_off_request_path(request_record)
      expect(response).to redirect_to(request_record)
      expect(request_record.reload.status).to eq("cancelled")
    end

    it "other employee cannot cancel request" do
      sign_in other_employee
      post cancel_time_off_request_path(request_record)
      expect(response).to redirect_to(root_path)
    end
  end
end
