// Import and register all your controllers from the importmap via controllers/**/*_controller
import { application } from "controllers/application"
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading"
eagerLoadControllersFrom("controllers", application)

// Composant tiers : bouton « copier dans le presse-papier »
// (https://www.stimulus-components.com/docs/stimulus-clipboard)
import Clipboard from "@stimulus-components/clipboard"
application.register("clipboard", Clipboard)
