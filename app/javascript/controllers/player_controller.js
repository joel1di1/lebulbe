import { Controller } from "@hotwired/stimulus"
import { PlayerSdk } from "@api.video/player-sdk"

// Loads the api.video player on demand, when the visitor clicks the
// thumbnail — never autoplays (cf. SPECIFICATIONS.md). For signed-in
// users, throttles WatchProgress saves on the player's "timeupdate" event.
const PROGRESS_SAVE_INTERVAL_SECONDS = 10

export default class extends Controller {
  static targets = ["thumbnail", "frame"]
  static values = { videoId: String, resumeAt: Number, contentId: Number, watchProgressUrl: String }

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

    if (this.hasWatchProgressUrlValue) {
      this.trackProgress(iframe)
    }
  }

  trackProgress(iframe) {
    const player = new PlayerSdk(iframe)
    let lastSavedAt = 0

    player.addEventListener("timeupdate", (event) => {
      const currentTime = Math.floor(event.currentTime)
      if (Math.abs(currentTime - lastSavedAt) < PROGRESS_SAVE_INTERVAL_SECONDS) return

      lastSavedAt = currentTime
      this.saveProgress(currentTime)
    })
  }

  saveProgress(positionSeconds) {
    const csrfToken = document.querySelector('meta[name="csrf-token"]')?.content

    fetch(this.watchProgressUrlValue, {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "X-CSRF-Token": csrfToken
      },
      body: JSON.stringify({
        watch_progress: {
          content_id: this.contentIdValue,
          position_seconds: positionSeconds
        }
      })
    })
  }
}
