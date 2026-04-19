module Api
  module V1
    class TimeOffRequestsController < BaseController
      def index
        requests = policy_scope(TimeOffRequest).order(created_at: :desc)
        pagy, requests = pagy(:offset, requests)
        render json: {
          data: requests.map { |r| TimeOffRequestSerializer.new(r).as_json[:data] },
          meta: { total: pagy.count, page: pagy.page, pages: pagy.last }
        }
      end

      def show
        request_record = TimeOffRequest.find(params[:id])
        authorize request_record
        render json: TimeOffRequestSerializer.new(request_record).as_json
      end

      def create
        request_record = current_user.time_off_requests.build(time_off_request_params)
        authorize request_record
        if request_record.save
          NotificationJob.perform_later("request_submitted", request_record.id)
          render json: TimeOffRequestSerializer.new(request_record).as_json, status: :created
        else
          render json: { errors: request_record.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        request_record = TimeOffRequest.find(params[:id])
        authorize request_record
        if request_record.update(time_off_request_params)
          render json: TimeOffRequestSerializer.new(request_record).as_json
        else
          render json: { errors: request_record.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def time_off_request_params
        params.require(:time_off_request).permit(:start_date, :end_date, :time_off_type_id, :notes)
      end
    end
  end
end
