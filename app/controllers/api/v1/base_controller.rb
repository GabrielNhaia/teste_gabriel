class Api::V1::BaseController < ApplicationController
    skip_before_action :verify_authenticity_token
    before_action :authenticate_user!

    respond_to :json

    rescue_from ActiveRecord::RecordNotFound, with: :not_found
    rescue_from ActiveRecord::RecordInvalid, with: :unprocessable_entity

    private

    def not_found(exception)
        render json: { error: exception.message }, status: :not_found
    end

    def unprocessable_entity(exception)
        render json: { errors: exception.record.errors.full_messages }, status: :unprocessable_entity
    end
end
