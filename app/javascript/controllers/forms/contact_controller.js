import { Controller } from "@hotwired/stimulus"
import Swal from "sweetalert2"

export default class extends Controller {
  static targets = ["cpf", "phone", "cep", "street", "neighborhood", "city", "state", "name", "number", "complement"]
  static values = { contactId: String }

  connect() {
    if (this.hasContactIdValue) {
      this.loadContact()
    }
    this.setupMasks()
  }

  setupMasks() {
    if (this.hasCpfTarget) {
      this.cpfTarget.addEventListener('input', (e) => {
        e.target.value = this.maskCPF(e.target.value)
      })
    }

    if (this.hasPhoneTarget) {
      this.phoneTarget.addEventListener('input', (e) => {
        e.target.value = this.maskPhone(e.target.value)
      })
    }

    if (this.hasCepTarget) {
      this.cepTarget.addEventListener('input', (e) => {
        e.target.value = this.maskCEP(e.target.value)
      })
    }
  }

  maskCPF(value) {
    return value
      .replace(/\D/g, '')
      .replace(/(\d{3})(\d)/, '$1.$2')
      .replace(/(\d{3})(\d)/, '$1.$2')
      .replace(/(\d{3})(\d{1,2})/, '$1-$2')
      .replace(/(-\d{2})\d+?$/, '$1')
  }

  maskPhone(value) {
    return value
      .replace(/\D/g, '')
      .replace(/(\d{2})(\d)/, '($1) $2')
      .replace(/(\d{5})(\d)/, '$1-$2')
      .replace(/(-\d{4})\d+?$/, '$1')
  }

  maskCEP(value) {
    return value
      .replace(/\D/g, '')
      .replace(/(\d{5})(\d)/, '$1-$2')
      .replace(/(-\d{3})\d+?$/, '$1')
  }

  async searchCep(event) {
    event.preventDefault()
    const cep = this.cepTarget.value.replace(/\D/g, '')

    if (cep.length !== 8) {
      Swal.fire({
        icon: 'error',
        text: 'CEP inválido',
        confirmButtonColor: '#1a1a1a'
      })
      return
    }

    try {
      const response = await fetch(`/api/v1/addresses/search_cep?cep=${cep}`, {
        headers: {
          'Accept': 'application/json'
        }
      })

      const data = await response.json()

      if (data.error) {
        Swal.fire({
          icon: 'error',
          text: data.error,
          confirmButtonColor: '#1a1a1a'
        })
        return
      }

      this.streetTarget.value = data.street || ''
      this.neighborhoodTarget.value = data.neighborhood || ''
      this.cityTarget.value = data.city || ''
      this.stateTarget.value = data.state || ''
    } catch (error) {
      Swal.fire({
        icon: 'error',
        text: 'Erro ao buscar CEP',
        confirmButtonColor: '#1a1a1a'
      })
    }
  }

  async submit(event) {
    event.preventDefault()
    const form = event.target
    const formData = new FormData(form)

    const contact = {
      name: formData.get('name'),
      cpf: formData.get('cpf').replace(/\D/g, ''),
      phone: formData.get('phone').replace(/\D/g, ''),
      cep: formData.get('cep').replace(/\D/g, ''),
      street: formData.get('street'),
      number: formData.get('number'),
      complement: formData.get('complement'),
      neighborhood: formData.get('neighborhood'),
      city: formData.get('city'),
      state: formData.get('state')
    }

    try {
      const response = await fetch('/api/v1/contacts', {
        method: 'POST',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
        body: JSON.stringify({ contact })
      })

      const data = await response.json()

      if (response.ok) {
        window.dispatchEvent(new CustomEvent('contact-created'))
        this.closeModal()
        Swal.fire({
          icon: 'success',
          text: 'Contato criado com sucesso!',
          toast: true,
          position: 'top-end',
          showConfirmButton: false,
          timer: 3000
        })
      } else {
        Swal.fire({
          icon: 'error',
          text: data.errors ? data.errors.join(', ') : 'Erro ao criar contato',
          confirmButtonColor: '#1a1a1a'
        })
      }
    } catch (error) {
      Swal.fire({
        icon: 'error',
        text: 'Erro ao criar contato',
        confirmButtonColor: '#1a1a1a'
      })
    }
  }

  async loadContact() {
    try {
      const response = await fetch(`/api/v1/contacts/${this.contactIdValue}`, {
        headers: {
          'Accept': 'application/json'
        }
      })

      const contact = await response.json()

      if (this.hasNameTarget) this.nameTarget.value = contact.name
      if (this.hasCpfTarget) this.cpfTarget.value = this.maskCPF(contact.cpf)
      if (this.hasPhoneTarget) this.phoneTarget.value = this.maskPhone(contact.phone)
      if (this.hasCepTarget) this.cepTarget.value = this.maskCEP(contact.cep)
      if (this.hasStreetTarget) this.streetTarget.value = contact.street
      if (this.hasNumberTarget) this.numberTarget.value = contact.number || ''
      if (this.hasComplementTarget) this.complementTarget.value = contact.complement || ''
      if (this.hasNeighborhoodTarget) this.neighborhoodTarget.value = contact.neighborhood
      if (this.hasCityTarget) this.cityTarget.value = contact.city
      if (this.hasStateTarget) this.stateTarget.value = contact.state
    } catch (error) {
      Swal.fire({
        icon: 'error',
        text: 'Erro ao carregar contato',
        confirmButtonColor: '#1a1a1a'
      })
    }
  }

  async update(event) {
    event.preventDefault()
    const form = event.target
    const formData = new FormData(form)

    const contact = {
      name: formData.get('name'),
      cpf: formData.get('cpf').replace(/\D/g, ''),
      phone: formData.get('phone').replace(/\D/g, ''),
      cep: formData.get('cep').replace(/\D/g, ''),
      street: formData.get('street'),
      number: formData.get('number'),
      complement: formData.get('complement'),
      neighborhood: formData.get('neighborhood'),
      city: formData.get('city'),
      state: formData.get('state')
    }

    try {
      const response = await fetch(`/api/v1/contacts/${this.contactIdValue}`, {
        method: 'PUT',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json'
        },
        body: JSON.stringify({ contact })
      })

      const data = await response.json()

      if (response.ok) {
        window.dispatchEvent(new CustomEvent('contact-updated'))
        this.closeModal()
        Swal.fire({
          icon: 'success',
          text: 'Contato atualizado com sucesso!',
          toast: true,
          position: 'top-end',
          showConfirmButton: false,
          timer: 3000
        })
      } else {
        Swal.fire({
          icon: 'error',
          text: data.errors ? data.errors.join(', ') : 'Erro ao atualizar contato',
          confirmButtonColor: '#1a1a1a'
        })
      }
    } catch (error) {
      Swal.fire({
        icon: 'error',
        text: 'Erro ao atualizar contato',
        confirmButtonColor: '#1a1a1a'
      })
    }
  }

  async delete(event) {
    event.preventDefault()

    const result = await Swal.fire({
      title: 'Excluir contato?',
      text: 'Esta ação não pode ser desfeita',
      icon: 'warning',
      showCancelButton: true,
      confirmButtonColor: '#dc3545',
      cancelButtonColor: '#6c757d',
      confirmButtonText: 'Sim, excluir',
      cancelButtonText: 'Cancelar'
    })

    if (!result.isConfirmed) {
      return
    }

    try {
      const response = await fetch(`/api/v1/contacts/${this.contactIdValue}`, {
        method: 'DELETE',
        headers: {
          'Accept': 'application/json'
        }
      })

      if (response.ok) {
        window.dispatchEvent(new CustomEvent('contact-deleted'))
        this.closeModal()
        Swal.fire({
          icon: 'success',
          text: 'Contato excluído com sucesso!',
          toast: true,
          position: 'top-end',
          showConfirmButton: false,
          timer: 3000
        })
      } else {
        Swal.fire({
          icon: 'error',
          text: 'Erro ao excluir contato',
          confirmButtonColor: '#1a1a1a'
        })
      }
    } catch (error) {
      Swal.fire({
        icon: 'error',
        text: 'Erro ao excluir contato',
        confirmButtonColor: '#1a1a1a'
      })
    }
  }

  closeModal() {
    const modal = document.getElementById('contact-modal')
    if (modal) {
      modal.innerHTML = ''
    }
  }
}
