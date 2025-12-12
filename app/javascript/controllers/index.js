// Import and register all your controllers from the importmap via controllers/**/*_controller
import { application } from "controllers/application"
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading"

// ============================================
// ESTRUTURA ORGANIZADA DE CONTROLLERS
// ============================================
//
// contacts/
//   └── list_controller.js       → contacts--list
//
// forms/
//   └── contact_controller.js    → forms--contact
//
// ui/
//   ├── modal_controller.js      → modal
//   └── search_controller.js     → search
//
// map/
//   └── map_controller.js        → map--map
//
// hello_controller.js            → hello
//
// ============================================

// Carrega todos os controllers automaticamente, incluindo subpastas
eagerLoadControllersFrom("controllers", application)

// Debug: Listar controllers registrados
console.log('Controllers Stimulus registrados:', Object.keys(application.router.modulesByIdentifier))



