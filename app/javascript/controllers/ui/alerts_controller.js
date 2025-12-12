import { Controller } from "@hotwired/stimulus"
import Swal from "sweetalert2"

// Controller para exibir alertas usando SweetAlert2
// Usage: <div data-controller="alerts" data-alerts-type-value="success" data-alerts-message-value="Mensagem">
export default class extends Controller {
  static values = {
    type: String,
    message: String
  }

  connect() {
    if (this.hasMessageValue && this.messageValue) {
      this.show()
    }
  }

  show() {
    const config = this.getConfig()
    
    Swal.fire(config).then(() => {
      this.element.remove()
    })
  }

  getConfig() {
    const baseConfig = {
      text: this.messageValue,
      confirmButtonText: 'OK',
      confirmButtonColor: '#1a1a1a',
      timer: 5000,
      timerProgressBar: true,
      toast: true,
      position: 'top-end',
      showConfirmButton: false,
      didOpen: (toast) => {
        toast.addEventListener('mouseenter', Swal.stopTimer)
        toast.addEventListener('mouseleave', Swal.resumeTimer)
      }
    }

    switch(this.typeValue) {
      case 'success':
        return { ...baseConfig, icon: 'success', iconColor: '#166534' }
      case 'error':
      case 'alert':
        return { ...baseConfig, icon: 'error', iconColor: '#991b1b' }
      case 'warning':
        return { ...baseConfig, icon: 'warning', iconColor: '#ca8a04' }
      case 'info':
        return { ...baseConfig, icon: 'info', iconColor: '#1e40af' }
      default:
        return { ...baseConfig, icon: 'info', iconColor: '#1e40af' }
    }
  }

  static showAlert(type, message) {
    const config = {
      icon: type,
      text: message,
      confirmButtonText: 'OK',
      confirmButtonColor: '#1a1a1a',
      timer: 5000,
      timerProgressBar: true,
      toast: true,
      position: 'top-end',
      showConfirmButton: false,
      didOpen: (toast) => {
        toast.addEventListener('mouseenter', Swal.stopTimer)
        toast.addEventListener('mouseleave', Swal.resumeTimer)
      }
    }

    Swal.fire(config)
  }

  static async confirm(title, text) {
    const result = await Swal.fire({
      title: title,
      text: text,
      icon: 'warning',
      showCancelButton: true,
      confirmButtonColor: '#dc3545',
      cancelButtonColor: '#6c757d',
      confirmButtonText: 'Sim, confirmar',
      cancelButtonText: 'Cancelar'
    })

    return result.isConfirmed
  }
}
