require 'rails_helper'

RSpec.describe GeocodingService, type: :service do
  describe '.get_coordinates' do
    context 'quando o endereço é válido' do
      let(:address) { 'Rua João Stenzowski, 657, Curitiba, PR' }
      let(:mock_result) do
        double(
          latitude: -25.484962458761853,
          longitude: -49.28580753203255,
          formatted_address: 'Rua João Stenzowski, 657 - Novo Mundo, Curitiba - PR, Brasil',
          state: 'Paraná',
          state_code: 'PR',
          address_components: nil
        )
      end

      before do
        allow(Geocoder).to receive(:search).and_return([ mock_result ])
      end

      it 'retorna as coordenadas e endereço formatado' do
        result = described_class.get_coordinates(address)

        expect(result).to include(
          latitude: -25.484962458761853,
          longitude: -49.28580753203255,
          formatted_address: 'Rua João Stenzowski, 657 - Novo Mundo, Curitiba - PR, Brasil'
        )
      end

      it 'chama o Geocoder.search' do
        described_class.get_coordinates(address)
        expect(Geocoder).to have_received(:search).at_least(:once)
      end
    end

    context 'quando o endereço está vazio' do
      it 'retorna erro de endereço inválido' do
        result = described_class.get_coordinates('')

        expect(result).to eq({ error: 'Endereço inválido' })
      end

      it 'não chama o Geocoder' do
        allow(Geocoder).to receive(:search)
        described_class.get_coordinates(nil)

        expect(Geocoder).not_to have_received(:search)
      end
    end

    context 'quando nenhuma coordenada é encontrada' do
      let(:address) { 'Endereço Inexistente 123' }

      before do
        allow(Geocoder).to receive(:search).and_return([])
      end

      it 'retorna erro de coordenadas não encontradas' do
        result = described_class.get_coordinates(address)

        expect(result).to eq({ error: 'Coordenadas não encontradas para este endereço' })
      end
    end

    context 'quando ocorre um erro na geocodificação' do
      let(:address) { 'Rua Teste, 123' }

      before do
        allow(Geocoder).to receive(:search).and_raise(StandardError, 'Timeout')
      end

      it 'retorna erro com a mensagem' do
        result = described_class.get_coordinates(address)

        expect(result).to eq({ error: 'Erro ao buscar coordenadas: Timeout' })
      end
    end
  end

  describe '.reverse_geocode' do
    context 'quando as coordenadas são válidas' do
      let(:latitude) { -25.484962458761853 }
      let(:longitude) { -49.28580753203255 }
      let(:mock_result) do
        double(
          formatted_address: 'Rua João Stenzowski, 657 - Novo Mundo, Curitiba - PR, Brasil',
          street: 'Rua João Stenzowski',
          city: 'Curitiba',
          state: 'Curitiba',
          country: 'Brasil'
        )
      end

      before do
        allow(Geocoder).to receive(:search).with([ latitude, longitude ]).and_return([ mock_result ])
      end

      it 'retorna o endereço e seus componentes' do
        result = described_class.reverse_geocode(latitude, longitude)

        expect(result).to include(
          formatted_address: 'Rua João Stenzowski, 657 - Novo Mundo, Curitiba - PR, Brasil',
          street: 'Rua João Stenzowski',
          city: 'Curitiba',
          state: 'Curitiba',
          country: 'Brasil'
        )
      end

      it 'chama o Geocoder.search com as coordenadas corretas' do
        described_class.reverse_geocode(latitude, longitude)
        expect(Geocoder).to have_received(:search).with([ latitude, longitude ])
      end
    end

    context 'quando as coordenadas estão vazias' do
      it 'retorna erro com latitude vazia' do
        result = described_class.reverse_geocode(nil, -49.28580753203255)

        expect(result).to eq({ error: 'Coordenadas inválidas' })
      end

      it 'retorna erro com longitude vazia' do
        result = described_class.reverse_geocode(-25.484962458761853, nil)

        expect(result).to eq({ error: 'Coordenadas inválidas' })
      end

      it 'não chama o Geocoder' do
        allow(Geocoder).to receive(:search)
        described_class.reverse_geocode(nil, nil)

        expect(Geocoder).not_to have_received(:search)
      end
    end

    context 'quando nenhum endereço é encontrado' do
      let(:latitude) { 0.0 }
      let(:longitude) { 0.0 }

      before do
        allow(Geocoder).to receive(:search).with([ latitude, longitude ]).and_return([])
      end

      it 'retorna erro de endereço não encontrado' do
        result = described_class.reverse_geocode(latitude, longitude)

        expect(result).to eq({ error: 'Endereço não encontrado para estas coordenadas' })
      end
    end

    context 'quando ocorre um erro na geocodificação reversa' do
      let(:latitude) { -25.484962458761853 }
      let(:longitude) { -49.28580753203255 }

      before do
        allow(Geocoder).to receive(:search).and_raise(StandardError, 'API Error')
      end

      it 'retorna erro com a mensagem' do
        result = described_class.reverse_geocode(latitude, longitude)

        expect(result).to eq({ error: 'Erro na geocodificação reversa: API Error' })
      end
    end
  end
end
