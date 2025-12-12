import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.loadContacts()
    
    window.addEventListener('contact-created', () => this.loadContacts())
    window.addEventListener('contact-updated', () => this.loadContacts())
    window.addEventListener('contact-deleted', () => this.loadContacts())
  }

  async loadContacts(searchTerm = '') {
    try {
      const url = searchTerm 
        ? `/api/v1/contacts?search=${encodeURIComponent(searchTerm)}`
        : '/api/v1/contacts'
        
      const response = await fetch(url, {
        headers: {
          'Accept': 'application/json'
        }
      })

      const contacts = await response.json()
      this.renderContacts(contacts)
    } catch (error) {
      this.element.innerHTML = '<div class="error">Erro ao carregar contatos</div>'
    }
  }

  renderContacts(contacts) {
    if (contacts.length === 0) {
      this.element.innerHTML = '<div class="empty-state">Nenhum contato encontrado</div>'
      return
    }

    this.element.innerHTML = ''
    
    contacts.forEach(contact => {
      const card = document.createElement('div')
      card.className = 'contact-card'
      card.dataset.contactId = contact.id
      
      card.innerHTML = `
        <div class="contact-header">
          <h3>${contact.name}</h3>
          <div class="contact-actions">
            <a href="/contacts/${contact.id}/edit" 
               class="btn btn-sm btn-secondary" 
               data-turbo-frame="contact-modal">
              Editar
            </a>
            <button class="btn btn-sm btn-primary show-on-map">
              Ver no Mapa
            </button>
          </div>
        </div>
        <div class="contact-body">
          <p><strong>CPF:</strong> ${this.formatCPF(contact.cpf)}</p>
          <p><strong>Telefone:</strong> ${this.formatPhone(contact.phone)}</p>
          <p><strong>Endereço:</strong> ${contact.street}, ${contact.number || 'S/N'}</p>
          <p>${contact.neighborhood} - ${contact.city}/${contact.state}</p>
          <p><strong>CEP:</strong> ${this.formatCEP(contact.cep)}</p>
        </div>
      `
      
      const mapButton = card.querySelector('.show-on-map')
      mapButton.addEventListener('click', () => {
        console.log('Botão "Ver no Mapa" clicado para contato:', contact)
        window.dispatchEvent(new CustomEvent('show-contact-on-map', { 
          detail: contact 
        }))
      })
      
      this.element.appendChild(card)
    })
  }

  formatCPF(cpf) {
    return cpf.replace(/(\d{3})(\d{3})(\d{3})(\d{2})/, '$1.$2.$3-$4')
  }

  formatPhone(phone) {
    return phone.replace(/(\d{2})(\d{5})(\d{4})/, '($1) $2-$3')
  }

  formatCEP(cep) {
    return cep.replace(/(\d{5})(\d{3})/, '$1-$2')
  }
}
