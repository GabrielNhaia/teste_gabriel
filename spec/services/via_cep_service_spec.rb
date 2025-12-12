require 'rails_helper'

RSpec.describe ViaCepService, type: :service do
  describe '.search_by_cep' do
    context 'quando o CEP é válido e encontrado' do
      let(:cep) { '81020-120' }
      let(:mock_response) do
        {
          'cep' => '81020-120',
          'logradouro' => 'Rua João Stenzowski',
          'complemento' => '',
          'bairro' => 'Novo Mundo',
          'localidade' => 'Curitiba',
          'uf' => 'PR',
          'ibge' => '4106902',
          'gia' => '',
          'ddd' => '41',
          'siafi' => '7535'
        }.to_json
      end

      before do
        stub_request(:get, "https://viacep.com.br/ws/81020120/json/")
          .to_return(status: 200, body: mock_response, headers: { 'Content-Type' => 'application/json' })
      end

      it 'retorna os dados do endereço' do
        result = described_class.search_by_cep(cep)

        expect(result).to include(
          cep: '81020-120',
          street: 'Rua João Stenzowski',
          complement: '',
          neighborhood: 'Novo Mundo',
          city: 'Curitiba',
          state: 'PR'
        )
      end

      it 'faz requisição HTTP para a API do ViaCep' do
        described_class.search_by_cep(cep)

        expect(WebMock).to have_requested(:get, "https://viacep.com.br/ws/81020120/json/")
      end
    end

    context 'quando o CEP tem formatação com traço' do
      let(:cep) { '81020-120' }
      let(:mock_response) do
        {
          'cep' => '81020-120',
          'logradouro' => 'Rua João Stenzowski',
          'bairro' => 'Novo Mundo',
          'localidade' => 'Curitiba',
          'uf' => 'PR'
        }.to_json
      end

      before do
        stub_request(:get, "https://viacep.com.br/ws/81020120/json/")
          .to_return(status: 200, body: mock_response)
      end

      it 'remove a formatação e faz a busca corretamente' do
        result = described_class.search_by_cep(cep)

        expect(result).to include(city: 'Curitiba')
        expect(WebMock).to have_requested(:get, "https://viacep.com.br/ws/81020120/json/")
      end
    end

    context 'quando o CEP não é encontrado' do
      let(:cep) { '99999-999' }
      let(:mock_response) { { 'erro' => true }.to_json }

      before do
        stub_request(:get, "https://viacep.com.br/ws/99999999/json/")
          .to_return(status: 200, body: mock_response)
      end

      it 'retorna erro de CEP não encontrado' do
        result = described_class.search_by_cep(cep)

        expect(result).to eq({ error: 'CEP não encontrado' })
      end
    end

    context 'quando o CEP é inválido' do
      it 'retorna erro com CEP vazio' do
        result = described_class.search_by_cep('')

        expect(result).to eq({ error: 'CEP não pode estar vazio' })
      end

      it 'retorna erro com CEP nil' do
        result = described_class.search_by_cep(nil)

        expect(result).to eq({ error: 'CEP não pode estar vazio' })
      end

      it 'retorna erro com CEP com menos de 8 dígitos' do
        result = described_class.search_by_cep('1234')

        expect(result).to eq({ error: 'CEP deve conter 8 dígitos' })
      end

      it 'retorna erro com CEP com mais de 8 dígitos' do
        result = described_class.search_by_cep('123456789')

        expect(result).to eq({ error: 'CEP deve conter 8 dígitos' })
      end
    end

    context 'quando ocorre timeout na requisição' do
      let(:cep) { '81020-120' }

      before do
        stub_request(:get, "https://viacep.com.br/ws/81020120/json/")
          .to_timeout
      end

      it 'retorna erro de consulta' do
        result = described_class.search_by_cep(cep)

        expect(result).to eq({ error: 'Erro ao consultar CEP' })
      end
    end

    context 'quando a API retorna erro 500' do
      let(:cep) { '81020-120' }

      before do
        stub_request(:get, "https://viacep.com.br/ws/81020120/json/")
          .to_return(status: 500, body: 'Internal Server Error')
      end

      it 'retorna erro de consulta' do
        result = described_class.search_by_cep(cep)

        expect(result).to eq({ error: 'Erro ao consultar CEP' })
      end
    end
  end

  describe '.search_address' do
    context 'quando os parâmetros são válidos' do
      let(:state) { 'PR' }
      let(:city) { 'Curitiba' }
      let(:street) { 'Stenzowski' }
      let(:mock_response) do
        [
          {
            'cep' => '81020-120',
            'logradouro' => 'Rua João Stenzowski',
            'complemento' => '',
            'bairro' => 'Novo Mundo',
            'localidade' => 'Curitiba',
            'uf' => 'PR'
          },
          {
            'cep' => '01310-200',
            'logradouro' => 'Rua João Stenzowski',
            'complemento' => '',
            'bairro' => 'Novo Mundo',
            'localidade' => 'Curitiba',
            'uf' => 'PR'
          }
        ].to_json
      end

      before do
        stub_request(:get, "https://viacep.com.br/ws/PR/Curitiba/Stenzowski/json/")
          .to_return(status: 200, body: mock_response)
      end

      it 'retorna array com múltiplos endereços' do
        result = described_class.search_address(state, city, street)

        expect(result).to be_an(Array)
        expect(result.size).to eq(2)
        expect(result.first).to include(
          cep: '81020-120',
          street: 'Rua João Stenzowski',
          city: 'Curitiba',
          state: 'PR'
        )
      end

      it 'faz requisição com URL encoding correto' do
        described_class.search_address(state, city, street)

        expect(WebMock).to have_requested(:get, "https://viacep.com.br/ws/PR/Curitiba/Stenzowski/json/")
      end
    end

    context 'quando nenhum endereço é encontrado' do
      let(:state) { 'PR' }
      let(:city) { 'CidadeInexistente' }
      let(:street) { 'RuaInexistente' }
      let(:mock_response) { [].to_json }

      before do
        stub_request(:get, "https://viacep.com.br/ws/PR/CidadeInexistente/RuaInexistente/json/")
          .to_return(status: 200, body: mock_response)
      end

      it 'retorna erro de endereço não encontrado' do
        result = described_class.search_address(state, city, street)

        expect(result).to eq({ error: 'Nenhum endereço encontrado' })
      end
    end

    context 'quando os parâmetros são inválidos' do
      it 'retorna erro com estado vazio' do
        result = described_class.search_address('', 'Curitiba', 'Stenzowski')

        expect(result).to eq({ error: 'Estado não pode estar vazio' })
      end

      it 'retorna erro com cidade vazia' do
        result = described_class.search_address('PR', '', 'Stenzowski')

        expect(result).to eq({ error: 'Cidade não pode estar vazia' })
      end

      it 'retorna erro com rua vazia' do
        result = described_class.search_address('PR', 'Curitiba', '')

        expect(result).to eq({ error: 'Rua não pode estar vazia' })
      end

      it 'retorna erro com estado com mais de 2 caracteres' do
        result = described_class.search_address('CUR', 'Curitiba', 'Stenzowski')

        expect(result).to eq({ error: 'Estado deve ter 2 caracteres' })
      end

      it 'retorna erro com rua com menos de 3 caracteres' do
        stub_request(:get, "https://viacep.com.br/ws/PR/Curitiba/AB/json/")
          .to_return(status: 400, body: { erro: true }.to_json)

        result = described_class.search_address('PR', 'Curitiba', 'AB')

        expect(result).to eq({ error: 'Erro ao consultar endereço' })
      end
    end

    context 'quando ocorre erro na requisição' do
      let(:state) { 'PR' }
      let(:city) { 'Curitiba' }
      let(:street) { 'Stenzowski' }

      before do
        stub_request(:get, "https://viacep.com.br/ws/PR/Curitiba/Stenzowski/json/")
          .to_timeout
      end

      it 'retorna erro genérico' do
        result = described_class.search_address(state, city, street)

        expect(result).to eq({ error: 'Erro ao consultar endereço' })
      end
    end
  end
end
