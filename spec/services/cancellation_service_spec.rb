require "rails_helper"

RSpec.describe CancellationService, type: :service do
  let(:vacation_type) { create(:vacation_type) }
  let(:user) { create(:user) }

  describe ".call" do
    it "cancels a pending request" do
      request = create(:time_off_request, user: user, time_off_type: vacation_type, status: :pending)
      result = CancellationService.call(time_off_request: request, user: user)
      expect(result[:success]).to be true
      expect(request.reload.status).to eq("cancelled")
    end

    it "cancels an approved request with start >= 10 days away" do
      request = build(:time_off_request, user: user, time_off_type: vacation_type,
                      start_date: Date.today + 10, end_date: Date.today + 12, status: :approved)
      request.save!(validate: false)
      result = CancellationService.call(time_off_request: request, user: user)
      expect(result[:success]).to be true
      expect(request.reload.status).to eq("cancelled")
    end

    it "fails for approved request with start < 10 days away" do
      request = build(:time_off_request, user: user, time_off_type: vacation_type,
                      start_date: Date.today + 5, end_date: Date.today + 7, status: :approved)
      request.save!(validate: false)
      result = CancellationService.call(time_off_request: request, user: user)
      expect(result[:success]).to be false
      expect(result[:errors].first).to include("Cannot cancel")
    end

    it "enqueues a notification job on success" do
      request = create(:time_off_request, user: user, time_off_type: vacation_type, status: :pending)
      expect {
        CancellationService.call(time_off_request: request, user: user)
      }.to have_enqueued_job(NotificationJob).with("cancelled", request.id)
    end
  end
end
