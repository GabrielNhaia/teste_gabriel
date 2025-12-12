class Api::V1::RegistrationsController < Devise::RegistrationsController
    skip_before_action :verify_authenticity_token
    before_action :authenticate_user!, only: [ :destroy ]
    respond_to :json

    def create
        build_resource(sign_up_params)

        if resource.save
            render json: {
            message: "Cadastro realizado com sucesso",
            user: {
                id: resource.id,
                email: resource.email
            }
            }, status: :created
        else
            render json: {
            errors: resource.errors.full_messages
            }, status: :unprocessable_entity
        end
    end

    def destroy
        current_user.destroy
        render json: { message: "Conta excluída com sucesso" }, status: :ok
    end

    private

    def sign_up_params
        params.require(:user).permit(:email, :password, :password_confirmation)
    end
end
