class UsersController < ApplicationController
  before_action :set_user, only: [ :show, :edit, :update ]

  def index
    authorize User
    @users = policy_scope(User).order(:last_name, :first_name)
    @pagy, @users = pagy(:offset, @users)
  end

  def show
    authorize @user
  end

  def edit
    authorize @user
    @departments = Department.all
  end

  def update
    authorize @user
    if @user.update(user_params)
      redirect_to @user, notice: "User updated."
    else
      @departments = Department.all
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_user
    @user = User.find(params[:id])
  end

  def user_params
    params.require(:user).permit(:first_name, :last_name, :email, :role, :department_id,
                                 :manager_id, :vacation_days_per_year)
  end
end
