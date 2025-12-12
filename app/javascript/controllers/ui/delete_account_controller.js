import { Controller } from "@hotwired/stimulus"
import Swal from "sweetalert2"

// Controller para confirmação de deleção de conta
export default class extends Controller {
  async confirm(event) {
    event.preventDefault()
    
    const result = await Swal.fire({
      title: 'Deletar sua conta?',
      html: `
        <p style="color: #666; margin-top: 1rem;">
          Esta ação não pode ser desfeita e todos os seus contatos serão 
          <strong style="color: #dc3545;">excluídos permanentemente</strong>!
        </p>
      `,
      icon: 'warning',
      showCancelButton: true,
      confirmButtonColor: '#dc3545',
      cancelButtonColor: '#6c757d',
      confirmButtonText: 'Sim, deletar minha conta',
      cancelButtonText: 'Cancelar',
      focusCancel: true
    })

    if (result.isConfirmed) {
      // Submete o formulário
      event.target.closest('form').submit()
    }
  }
}
