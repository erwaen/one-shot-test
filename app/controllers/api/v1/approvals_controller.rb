module Api
  module V1
    class ApprovalsController < BaseController
      def create
        time_off_request = TimeOffRequest.find(params[:time_off_request_id])
        approval = Approval.new(time_off_request: time_off_request, approver: current_user,
                                step: params[:step] || :manager)
        authorize approval

        result = ApprovalService.call(time_off_request: time_off_request, approver: current_user,
                                      notes: params[:notes])
        if result[:success]
          render json: ApprovalSerializer.new(time_off_request.approvals.last).as_json, status: :created
        else
          render json: { errors: result[:errors] }, status: :unprocessable_entity
        end
      end
    end
  end
end
