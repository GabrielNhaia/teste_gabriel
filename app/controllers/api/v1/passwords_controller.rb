class Api::V1::PasswordsController < Devise::PasswordsController
  skip_before_action :verify_authenticity_token
  respond_to :json
    def create
        user = User.find_by(email: params[:user][:email])

        if user
            user.send_reset_password_instructions
            render json: { message: "Instruções de recuperação de senha enviadas para o e-mail" }, status: :ok
        else
            render json: { errors: [ "Email não encontrado" ] }, status: :unprocessable_entity
        end
    end

    def update
        user = User.reset_password_by_token({
            reset_password_token: params[:user][:reset_password_token],
            password: params[:user][:password],
            password_confirmation: params[:user][:password_confirmation]
        })

        if user.errors.empty?
            render json: { message: "Senha alterada com sucesso" }, status: :ok
        else
            render json: { errors: user.errors.full_messages }, status: :unprocessable_entity
        end
    end
end
