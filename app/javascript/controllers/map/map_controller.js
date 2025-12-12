import { Controller } from "@hotwired/stimulus"
import Swal from "sweetalert2"

export default class extends Controller {
  map = null
  markers = []
  infoWindow = null

  connect() {
    if (typeof google !== 'undefined') {
      this.initMap()
    } else {
      console.log('Aguardando Google Maps carregar...')
      const checkGoogleMaps = setInterval(() => {
        if (typeof google !== 'undefined') {
          console.log('Google Maps carregado!')
          clearInterval(checkGoogleMaps)
          this.initMap()
        }
      }, 100)
    }
    
    window.addEventListener('show-contact-on-map', (event) => {
      this.showContactOnMap(event.detail)
    })

    window.addEventListener('contact-created', () => this.loadAllMarkers())
    window.addEventListener('contact-updated', () => this.loadAllMarkers())
    window.addEventListener('contact-deleted', () => this.loadAllMarkers())
  }

  initMap() {
    const defaultCenter = { lat: -23.550520, lng: -46.633308 }
    
    this.map = new google.maps.Map(this.element, {
      zoom: 12,
      center: defaultCenter,
      mapTypeControl: true,
      fullscreenControl: true,
      streetViewControl: true
    })

    this.infoWindow = new google.maps.InfoWindow()
    this.loadAllMarkers()
  }

  async loadAllMarkers() {
    try {
      const response = await fetch('/api/v1/contacts', {
        headers: {
          'Accept': 'application/json'
        }
      })

      const contacts = await response.json()
      this.clearMarkers()
      
      contacts.forEach(contact => {
        if (contact.latitude && contact.longitude) {
          this.addMarker(contact)
        }
      })

      if (contacts.length > 0 && contacts[0].latitude) {
        const bounds = new google.maps.LatLngBounds()
        contacts.forEach(contact => {
          if (contact.latitude && contact.longitude) {
            bounds.extend(new google.maps.LatLng(contact.latitude, contact.longitude))
          }
        })
        this.map.fitBounds(bounds)
      }
    } catch (error) {
      console.error('Erro ao carregar marcadores:', error)
    }
  }

  addMarker(contact) {
    const position = {
      lat: parseFloat(contact.latitude),
      lng: parseFloat(contact.longitude)
    }

    const marker = new google.maps.Marker({
      position: position,
      map: this.map,
      title: contact.name,
      animation: google.maps.Animation.DROP
    })

    const contentString = `
      <div class="info-window">
        <h3>${contact.name}</h3>
        <p><strong>CPF:</strong> ${this.formatCPF(contact.cpf)}</p>
        <p><strong>Telefone:</strong> ${this.formatPhone(contact.phone)}</p>
        <p><strong>Endereço:</strong><br>
          ${contact.street}, ${contact.number || 'S/N'}<br>
          ${contact.neighborhood} - ${contact.city}/${contact.state}<br>
          CEP: ${this.formatCEP(contact.cep)}
        </p>
      </div>
    `

    marker.addListener('click', () => {
      this.infoWindow.setContent(contentString)
      this.infoWindow.open(this.map, marker)
    })

    this.markers.push(marker)
  }

  clearMarkers() {
    this.markers.forEach(marker => marker.setMap(null))
    this.markers = []
  }

  showContactOnMap(contact) {
    if (!contact.latitude || !contact.longitude) {
      Swal.fire({
        icon: 'warning',
        title: 'Coordenadas não encontradas',
        text: 'Este contato não possui coordenadas geográficas',
        confirmButtonText: 'Entendi'
      })
      return
    }

    const position = {
      lat: parseFloat(contact.latitude),
      lng: parseFloat(contact.longitude)
    }

    this.map.setCenter(position)
    this.map.setZoom(15)

    const marker = this.markers.find(m => {
      const markerPos = m.getPosition()
      const latMatch = Math.abs(markerPos.lat() - position.lat) < 0.00001
      const lngMatch = Math.abs(markerPos.lng() - position.lng) < 0.00001
      return latMatch && lngMatch
    })

    if (marker) {
      marker.setAnimation(google.maps.Animation.BOUNCE)
      setTimeout(() => marker.setAnimation(null), 2000)

      const contentString = `
        <div class="info-window">
          <h3>${contact.name}</h3>
          <p><strong>CPF:</strong> ${this.formatCPF(contact.cpf)}</p>
          <p><strong>Telefone:</strong> ${this.formatPhone(contact.phone)}</p>
          <p><strong>Endereço:</strong><br>
            ${contact.street}, ${contact.number || 'S/N'}<br>
            ${contact.neighborhood} - ${contact.city}/${contact.state}<br>
            CEP: ${this.formatCEP(contact.cep)}
          </p>
        </div>
      `

      this.infoWindow.setContent(contentString)
      this.infoWindow.open(this.map, marker)
    } else {
      console.warn('Marcador não encontrado para este contato')
    }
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
