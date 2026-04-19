require "rails_helper"

RSpec.describe "Users", type: :request do
  let(:admin) { create(:user, :admin) }
  let(:employee) { create(:user, role: :employee) }

  describe "GET /users" do
    it "admin can list users" do
      sign_in admin
      get users_path
      expect(response).to have_http_status(:ok)
    end

    it "employee cannot list users" do
      sign_in employee
      get users_path
      expect(response).to redirect_to(root_path)
    end
  end

  describe "GET /users/:id" do
    it "admin can view any user" do
      sign_in admin
      get user_path(employee)
      expect(response).to have_http_status(:ok)
    end

    it "user can view their own profile" do
      sign_in employee
      get user_path(employee)
      expect(response).to have_http_status(:ok)
    end

    it "employee cannot view another employee" do
      other = create(:user, role: :employee)
      sign_in employee
      get user_path(other)
      expect(response).to redirect_to(root_path)
    end
  end

  describe "GET /users/:id/edit" do
    it "admin can edit any user" do
      sign_in admin
      get edit_user_path(employee)
      expect(response).to have_http_status(:ok)
    end

    it "employee cannot edit a user" do
      sign_in employee
      get edit_user_path(employee)
      expect(response).to redirect_to(root_path)
    end
  end

  describe "PATCH /users/:id" do
    it "admin can update a user" do
      sign_in admin
      patch user_path(employee), params: { user: { first_name: "Updated" } }
      expect(response).to redirect_to(employee)
      expect(employee.reload.first_name).to eq("Updated")
    end

    it "employee cannot update a user" do
      sign_in employee
      patch user_path(employee), params: { user: { first_name: "Hack" } }
      expect(response).to redirect_to(root_path)
    end
  end
end
