class TimeOffRequestsController < ApplicationController
  before_action :set_time_off_request, only: [ :show, :edit, :update, :destroy, :approve, :deny, :cancel ]

  def index
    @time_off_requests = policy_scope(TimeOffRequest).order(created_at: :desc)
    @pagy, @time_off_requests = pagy(:offset, @time_off_requests)
  end

  def show
    authorize @time_off_request
  end

  def new
    @time_off_request = TimeOffRequest.new
    authorize @time_off_request
    @time_off_types = TimeOffType.all
  end

  def create
    @time_off_request = current_user.time_off_requests.build(time_off_request_params)
    authorize @time_off_request
    if @time_off_request.save
      NotificationJob.perform_later("request_submitted", @time_off_request.id)
      redirect_to @time_off_request, notice: "Time-off request submitted successfully."
    else
      @time_off_types = TimeOffType.all
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    authorize @time_off_request
    @time_off_types = TimeOffType.all
  end

  def update
    authorize @time_off_request
    if @time_off_request.update(time_off_request_params)
      redirect_to @time_off_request, notice: "Time-off request updated."
    else
      @time_off_types = TimeOffType.all
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    authorize @time_off_request
    @time_off_request.destroy!
    redirect_to time_off_requests_path, notice: "Time-off request deleted."
  end

  def approve
    authorize @time_off_request, :approve?
    result = ApprovalService.call(time_off_request: @time_off_request, approver: current_user,
                                  notes: params[:notes])
    if result[:success]
      redirect_to @time_off_request, notice: "Request approved."
    else
      redirect_to @time_off_request, alert: result[:errors].join(", ")
    end
  end

  def deny
    authorize @time_off_request, :deny?
    @time_off_request.update!(status: :denied)
    NotificationJob.perform_later("denied", @time_off_request.id)
    redirect_to @time_off_request, notice: "Request denied."
  end

  def cancel
    authorize @time_off_request, :cancel?
    result = CancellationService.call(time_off_request: @time_off_request, user: current_user)
    if result[:success]
      redirect_to @time_off_request, notice: "Request cancelled."
    else
      redirect_to @time_off_request, alert: result[:errors].join(", ")
    end
  end

  private

  def set_time_off_request
    @time_off_request = TimeOffRequest.find(params[:id])
  end

  def time_off_request_params
    params.require(:time_off_request).permit(:start_date, :end_date, :time_off_type_id, :notes)
  end
end
