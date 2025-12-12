import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  connect() {
    this.timeout = null
  }

  perform(event) {
    clearTimeout(this.timeout)
    
    this.timeout = setTimeout(() => {
      const searchTerm = event.target.value
      const contactsController = this.application.getControllerForElementAndIdentifier(
        document.querySelector('[data-controller="contacts--list"]'),
        'contacts--list'
      )
      
      if (contactsController) {
        contactsController.loadContacts(searchTerm)
      }
    }, 300)
  }
}
