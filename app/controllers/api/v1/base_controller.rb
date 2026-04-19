module Api
  module V1
    class BaseController < ActionController::API
      include Pundit::Authorization
      include Pagy::Method
      include ActionController::HttpAuthentication::Basic::ControllerMethods

      before_action :authenticate_user!

      rescue_from Pundit::NotAuthorizedError do
        render json: { errors: [ "Forbidden" ] }, status: :forbidden
      end

      rescue_from ActiveRecord::RecordNotFound do
        render json: { errors: [ "Not found" ] }, status: :not_found
      end

      private

      def authenticate_user!
        authenticate_with_http_basic do |email, password|
          user = User.find_by(email: email)
          if user&.valid_password?(password)
            @current_user = user
          end
        end

        unless @current_user
          render json: { errors: [ "Unauthorized" ] }, status: :unauthorized
        end
      end

      def current_user
        @current_user
      end
    end
  end
end
