module Api
  module V1
    class UsersController < BaseController
      def index
        authorize User
        users = policy_scope(User).order(:last_name, :first_name)
        pagy, users = pagy(:offset, users)
        render json: {
          data: users.map { |u| UserSerializer.new(u).as_json[:data] },
          meta: { total: pagy.count, page: pagy.page, pages: pagy.last }
        }
      end

      def show
        user = User.find(params[:id])
        authorize user
        render json: UserSerializer.new(user).as_json
      end
    end
  end
end
