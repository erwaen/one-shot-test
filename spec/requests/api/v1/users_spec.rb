require "rails_helper"

RSpec.describe "Api::V1::Users", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:employee) { create(:user, role: :employee) }
  let(:headers) do
    credentials = Base64.strict_encode64("#{admin.email}:password123")
    { "Authorization" => "Basic #{credentials}" }
  end

  describe "GET /api/v1/users" do
    it "returns 200 for admin" do
      get "/api/v1/users", headers: headers
      expect(response).to have_http_status(:ok)
      json = JSON.parse(response.body)
      expect(json["data"]).to be_an(Array)
    end

    it "returns 403 for employee" do
      credentials = Base64.strict_encode64("#{employee.email}:password123")
      get "/api/v1/users", headers: { "Authorization" => "Basic #{credentials}" }
      expect(response).to have_http_status(:forbidden)
    end
  end

  describe "GET /api/v1/users/:id" do
    it "admin can view any user" do
      get "/api/v1/users/#{employee.id}", headers: headers
      expect(response).to have_http_status(:ok)
    end
  end
end
