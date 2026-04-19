require "rails_helper"

RSpec.describe "Api::V1::TimeOffRequests", type: :request do
  let(:vacation_type) { create(:vacation_type) }
  let(:admin) { create(:user, :admin) }
  let(:employee) { create(:user, role: :employee) }
  let(:headers) do
    credentials = Base64.strict_encode64("#{admin.email}:password123")
    { "Authorization" => "Basic #{credentials}", "Content-Type" => "application/json" }
  end
  let(:employee_headers) do
    credentials = Base64.strict_encode64("#{employee.email}:password123")
    { "Authorization" => "Basic #{credentials}", "Content-Type" => "application/json" }
  end

  describe "GET /api/v1/time_off_requests" do
    it "returns 200 with requests for admin" do
      create(:time_off_request, user: employee, time_off_type: vacation_type)
      get "/api/v1/time_off_requests", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["data"]).to be_an(Array)
    end

    it "returns 401 without credentials" do
      get "/api/v1/time_off_requests"
      expect(response).to have_http_status(:unauthorized)
    end
  end

  describe "GET /api/v1/time_off_requests/:id" do
    it "returns the request" do
      req = create(:time_off_request, user: admin, time_off_type: vacation_type)
      get "/api/v1/time_off_requests/#{req.id}", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["data"]["id"]).to eq(req.id.to_s)
    end

    it "returns 404 for non-existent record" do
      get "/api/v1/time_off_requests/999999", headers: headers
      expect(response).to have_http_status(:not_found)
    end
  end

  describe "POST /api/v1/time_off_requests" do
    let(:params) do
      {
        time_off_request: {
          time_off_type_id: vacation_type.id,
          start_date: (Date.today + 7).to_s,
          end_date: (Date.today + 9).to_s,
          notes: "API test"
        }
      }
    end

    it "creates a request" do
      expect {
        post "/api/v1/time_off_requests", params: params.to_json, headers: headers
      }.to change(TimeOffRequest, :count).by(1)
      expect(response).to have_http_status(:created)
    end

    it "returns 422 for invalid params" do
      post "/api/v1/time_off_requests", params: { time_off_request: { start_date: "" } }.to_json, headers: headers
      expect(response).to have_http_status(:unprocessable_entity)
    end
  end

  describe "PATCH /api/v1/time_off_requests/:id" do
    it "updates a request" do
      req = create(:time_off_request, user: admin, time_off_type: vacation_type)
      patch "/api/v1/time_off_requests/#{req.id}",
            params: { time_off_request: { notes: "Updated" } }.to_json,
            headers: headers
      expect(response).to have_http_status(:ok)
    end
  end
end
