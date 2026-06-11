import { Controller } from "@hotwired/stimulus"

// Uploads a video file directly from the browser to api.video using a
// delegated upload token, without exposing the api.video API key
// (cf. SPECIFICATIONS.md §7, M3 upload flow).
export default class extends Controller {
  static targets = ["input", "progressContainer", "progressBar", "status"]
  static values = { token: String, videoId: String, callbackUrl: String, uploadUrl: String }

  upload() {
    const file = this.inputTarget.files[0]
    if (!file) return

    this.inputTarget.disabled = true
    this.progressContainerTarget.classList.remove("hidden")
    this.statusTarget.textContent = "Envoi en cours…"

    // Le videoId se transmet dans le corps multipart (l'API de production
    // n'associe pas l'upload à la vidéo via la query string).
    const formData = new FormData()
    formData.append("file", file)
    formData.append("videoId", this.videoIdValue)

    const xhr = new XMLHttpRequest()
    xhr.open("POST", `${this.uploadUrlValue}?token=${this.tokenValue}`)

    xhr.upload.addEventListener("progress", (event) => {
      if (!event.lengthComputable) return

      const percent = Math.round((event.loaded / event.total) * 100)
      this.progressBarTarget.style.width = `${percent}%`
      this.statusTarget.textContent = `Envoi en cours… ${percent}%`
    })

    xhr.addEventListener("load", () => {
      if (xhr.status >= 200 && xhr.status < 300) {
        this.statusTarget.textContent = "Envoi terminé, traitement en cours…"
        this.notifyServer()
      } else {
        this.handleError()
      }
    })

    xhr.addEventListener("error", () => this.handleError())

    xhr.send(formData)
  }

  notifyServer() {
    const csrfToken = document.querySelector('meta[name="csrf-token"]')?.content

    fetch(this.callbackUrlValue, {
      method: "PATCH",
      headers: { "X-CSRF-Token": csrfToken, Accept: "application/json" }
    }).then(() => window.location.reload())
  }

  handleError() {
    this.statusTarget.textContent = "Erreur lors de l'envoi. Merci de réessayer."
    this.inputTarget.disabled = false
  }
}
