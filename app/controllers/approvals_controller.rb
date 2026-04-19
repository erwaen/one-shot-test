class ApprovalsController < ApplicationController
  def create
    @time_off_request = TimeOffRequest.find(params[:time_off_request_id])
    @approval = Approval.new(time_off_request: @time_off_request, approver: current_user,
                             step: params[:step] || :manager)
    authorize @approval

    result = ApprovalService.call(time_off_request: @time_off_request, approver: current_user,
                                  notes: params[:notes])
    if result[:success]
      redirect_to @time_off_request, notice: "Approval recorded."
    else
      redirect_to @time_off_request, alert: result[:errors].join(", ")
    end
  end
end
