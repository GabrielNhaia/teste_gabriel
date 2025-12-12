# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
# Example:
#
#   ["Action", "Comedy", "Drama", "Horror"].each do |genre_name|
#     MovieGenre.find_or_create_by!(name: genre_name)
#   end

# Criar usuário de teste
puts "Criando usuário de teste..."
user = User.find_or_create_by!(email: "user@user.com") do |u|
  u.password = "123456"
  u.password_confirmation = "123456"
end
puts "Usuário criado: #{user.email}"

# Criar contatos de exemplo
puts "\nCriando contatos..."

contatos = [
  {
    name: "João Silva",
    cpf: "11144477735",
    phone: "(11) 98765-4321",
    cep: "80630-270",
    street: "Rua Florindo José Moreschi",
    number: "30",
    complement: "ap 456",
    neighborhood: "Guaíra",
    city: "Curitiba",
    state: "PR"
  },
  {
    name: "Gabriel Nhaia",
    cpf: "98765432100",
    phone: "(21) 99876-5432",
    cep: "81020-120",
    street: "Rua João Stenzowski",
    number: "657",
    complement: "Sobrado 2",
    neighborhood: "Novo Mundo",
    city: "Curitiba",
    state: "PR"
  },
  {
    name: "Pedro Oliveira",
    cpf: "39053344705",  # CPF válido
    phone: "(31) 97654-3210",
    cep: "80740-000",
    street: "Al. Júlia da Costa",
    number: "3186",
    complement: "",
    neighborhood: "São Francisco",
    city: "Curitiba",
    state: "PR"
  }
]

contatos.each do |contato_data|
  contato = Contact.find_or_initialize_by(cpf: contato_data[:cpf])
  contato.assign_attributes(contato_data.merge(user: user))
  
  if contato.save
    puts "✓ Contato criado: #{contato.name} - Lat: #{contato.latitude}, Lng: #{contato.longitude}"
  else
    puts "✗ Erro ao criar #{contato_data[:name]}: #{contato.errors.full_messages.join(', ')}"
  end
end

puts "\n#{Contact.count} contatos criados no total."
