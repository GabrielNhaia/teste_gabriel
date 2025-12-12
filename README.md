# Sistema de Gestão de Contatos

Desenvolvido por **Gabriel Nhaia** como teste técnico.

## 📋 Sobre o Projeto

Sistema completo de gestão de contatos com endereços, desenvolvido em Ruby on Rails 8. O projeto oferece uma interface web moderna e uma API RESTful, com integração ao Google Maps para visualização geográfica dos contatos e integração com a API ViaCEP para busca automática de endereços.

## 🚀 Tecnologias Utilizadas

### Backend
- **Ruby on Rails 8.0.3** - Framework principal
- **SQLite3** - Banco de dados
- **Devise 4.9.4** - Autenticação de usuários
- **Devise-JWT** - Autenticação via tokens JWT para API
- **Geocoder** - Geolocalização de endereços (provider: Nominatim)
- **dotenv-rails** - Gerenciamento de variáveis de ambiente
- **rack-cors** - Suporte CORS para API

### Frontend
- **Hotwire (Turbo + Stimulus)** - Framework JavaScript
- **Importmap** - Gerenciamento de módulos JavaScript sem bundler
- **Google Maps JavaScript API** - Visualização de mapas interativos
- **CSS puro** - Design system minimalista e responsivo

### Validações e Utilidades
- **cpf_cnpj** - Validação de CPF brasileiro
- **ViaCEP API** - Busca automática de endereços por CEP

## ✨ Funcionalidades

### Interface Web
- ✅ Sistema de autenticação completo (login, cadastro, recuperação de senha)
- ✅ Dashboard com mapa interativo mostrando localização dos contatos
- ✅ CRUD completo de contatos com modais
- ✅ Busca em tempo real de contatos
- ✅ Integração com ViaCEP para preenchimento automático de endereço
- ✅ Geocodificação automática de endereços
- ✅ Visualização de contatos no Google Maps com marcadores
- ✅ Máscaras de formatação (CPF, telefone, CEP)
- ✅ Design minimalista e responsivo

### API RESTful
- ✅ Autenticação JWT
- ✅ Endpoints completos para gestão de contatos
- ✅ Busca de endereços por CEP
- ✅ Geocodificação de endereços
- ✅ Documentação de rotas

## 🏗️ Arquitetura

### Estrutura de Controllers
```
app/controllers/
├── users/
│   ├── sessions_controller.rb      # Autenticação web
│   ├── registrations_controller.rb # Cadastro web
│   └── passwords_controller.rb     # Recuperação de senha web
└── api/v1/
    ├── sessions_controller.rb      # Login JWT
    ├── registrations_controller.rb # Registro JWT
    ├── contacts_controller.rb      # CRUD de contatos
    ├── addresses_controller.rb     # Busca de endereços
    └── passwords_controller.rb     # Recuperação de senha API
```

### Estrutura de Stimulus Controllers
```
app/javascript/controllers/
├── contacts/
│   └── list_controller.js         # Renderização da lista
├── forms/
│   └── contact_controller.js      # Formulários e máscaras
├── ui/
│   ├── modal_controller.js        # Gerenciamento de modais
│   └── search_controller.js       # Busca em tempo real
└── map/
    └── map_controller.js          # Integração Google Maps
```

### Modelos
- **User** - Usuário do sistema com Devise + JWT
- **Contact** - Contato com endereço completo e geocodificação automática

## 🔐 Segurança
- **Senhas Criptografadas**: Utilizando Devise com bcrypt.
- **Autenticação JWT**: Tokens seguros para consumo da API.
- **Proteção CSRF**: Implementada para evitar ataques em formulários.

## 🔧 Configuração e Execução

### Pré-requisitos
- Ruby 3.2+
- Rails 8.0.3
- SQLite3
- Conta Google Cloud (para Google Maps API)

### Instalação

1. Clone o repositório
```bash
git clone [url-do-repositorio]
cd teste_gabriel
```

2. Instale as dependências
```bash
bundle install
```

3. Configure as variáveis de ambiente
```bash
# Crie um arquivo .env na raiz do projeto
DEVISE_JWT_SECRET_KEY=seu_token_aqui
GOOGLE_MAPS_API_KEY=sua_chave_aqui

GMAIL_USERNAME=email_aqui
GMAIL_APP_PASSWORD=app_password_gerado
```
Para gerar app password. https://myaccount.google.com/apppasswords

4. Configure o banco de dados
```bash
rails db:create
rails db:migrate
rails db:seed
```

5. Inicie o servidor
```bash
rails server
```

6. Acesse a aplicação
```
http://localhost:3000
```

### Credenciais de Teste
- **Email**: user@user.com
- **Senha**: 123456

## 📍 Dados de Exemplo

O banco vem populado com 3 contatos geocodificados:
- João Silva - Curitiba, PR
- Gabriel Nhaia - Curitiba, PR
- Pedro Oliveira - Curitiba, PR

## 🌐 Rotas da API

### Autenticação
- `POST /api/v1/signup` - Criar conta
- `POST /api/v1/login` - Login (retorna JWT token)
- `DELETE /api/v1/logout` - Logout

### Contatos
- `GET /api/v1/contacts` - Listar contatos
- `POST /api/v1/contacts` - Criar contato
- `GET /api/v1/contacts/:id` - Detalhes do contato
- `PUT /api/v1/contacts/:id` - Atualizar contato
- `DELETE /api/v1/contacts/:id` - Deletar contato

### Endereços
- `GET /api/v1/addresses/search_cep?cep=81020120` - Buscar por CEP
- `POST /api/v1/addresses/geocode` - Geocodificar endereço

## 🔐 Autenticação Dual

O sistema implementa dois tipos de autenticação:
- **Web**: Sessões tradicionais do Devise para interface web
- **API**: JWT tokens para consumo via API

Configuração especial no Devise garante que JWT só seja aplicado em rotas `/api/v1/*`, mantendo as sessões web funcionando corretamente.

## 📦 Estrutura de Dados

### Contact Model
```ruby
- name: string (obrigatório)
- cpf: string (obrigatório, validado)
- phone: string (obrigatório)
- cep: string (obrigatório)
- address: string (obrigatório)
- number: string
- complement: string
- neighborhood: string (obrigatório)
- city: string (obrigatório)
- state: string (obrigatório)
- latitude: decimal
- longitude: decimal
- user_id: integer (relacionamento)
```

## 🧪 Testes
O sistema possui testes unitários para os principais serviços:
- **ViaCepService**: Testes de busca por CEP e endereço, incluindo casos de erro.
- **GeocodingService**: Testes de geocodificação direta e reversa.

Para rodar os testes:
```bash
bundle exec rspec
```

## 👨‍💻 Desenvolvedor

**Gabriel Nhaia**
- Projeto desenvolvido como teste técnico