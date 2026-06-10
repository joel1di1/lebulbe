import { Controller } from "@hotwired/stimulus"

// Loads the api.video player on demand, when the visitor clicks the
// thumbnail — never autoplays (cf. SPECIFICATIONS.md).
export default class extends Controller {
  static targets = ["thumbnail", "frame"]
  static values = { videoId: String, resumeAt: Number }

  play() {
    const url = new URL(`https://embed.api.video/vod/${this.videoIdValue}`)
    if (this.resumeAtValue > 0) {
      url.hash = `t=${Math.floor(this.resumeAtValue)}`
    }

    const iframe = document.createElement("iframe")
    iframe.src = url.toString()
    iframe.title = "Lecteur vidéo"
    iframe.allow = "fullscreen; picture-in-picture"
    iframe.allowFullscreen = true
    iframe.setAttribute("frameborder", "0")
    iframe.classList.add("absolute", "inset-0", "w-full", "h-full")

    this.frameTarget.replaceChildren(iframe)
    this.frameTarget.classList.remove("hidden")
    this.thumbnailTarget.classList.add("hidden")
  }
}
