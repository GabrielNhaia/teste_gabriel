class Api::V1::SessionsController < Devise::SessionsController
    skip_before_action :verify_authenticity_token
    before_action :authenticate_user!, only: [ :destroy ]
    respond_to :json

    def create
        user = User.find_by(email: params[:user][:email])

        if user&.valid_password?(params[:user][:password])
            sign_in(user)
            render json: {
            message: "Login realizado com sucesso",
            user: {
                id: user.id,
                email: user.email
            }
            }, status: :ok
        else
            render json: { error: "Email ou senha inválidos" }, status: :unauthorized
        end
    end

    def destroy
        if current_user
            sign_out(current_user)
            render json: { message: "Logout realizado com sucesso" }, status: :ok
        else
            render json: { error: "Usuário não está autenticado" }, status: :unauthorized
        end
    end
end
