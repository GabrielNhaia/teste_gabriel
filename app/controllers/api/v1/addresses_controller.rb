class Api::V1::AddressesController < Api::V1::BaseController
    def search_by_cep
        cep = params[:cep]
        result = ViaCepService.search_by_cep(cep)

        if result[:error]
            render json: { error: result[:error] }, status: :unprocessable_entity
        else
            render json: result, status: :ok
        end
    end

    def search_by_address
        state = params[:state]
        city = params[:city]
        street = params[:street]

        result = ViaCepService.search_address(state, city, street)

        if result[:error]
            render json: { error: result[:error] }, status: :unprocessable_entity
        else
            render json: result, status: :ok
        end
    end

    def geocode
        address = params[:address]
        result = GeocodingService.get_coordinates(address)

        if result[:error]
            render json: { error: result[:error] }, status: :unprocessable_entity
        else
            render json: result, status: :ok
        end
    end
end
