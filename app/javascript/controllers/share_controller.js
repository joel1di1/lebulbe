import { Controller } from "@hotwired/stimulus"

// Sharing actions for a Contenu page: Bluesky/Mastodon intents, copy link
// and email — no third-party embeds (cf. SPECIFICATIONS.md sobriety goals).
export default class extends Controller {
  static values = { url: String, text: String }

  shareOnMastodon() {
    const instance = window.prompt("Sur quelle instance Mastodon partager ?")
    if (!instance) return

    const host = instance.replace(/^https?:\/\//, "").replace(/\/$/, "")
    const shareUrl = new URL(`https://${host}/share`)
    shareUrl.searchParams.set("text", `${this.textValue} ${this.urlValue}`)

    window.open(shareUrl.toString(), "_blank", "noopener")
  }

  async copyLink() {
    await navigator.clipboard.writeText(this.urlValue)

    const button = this.element.querySelector("[data-share-target='copyLabel']")
    if (!button) return

    const original = button.textContent
    button.textContent = "Lien copié !"
    setTimeout(() => { button.textContent = original }, 2000)
  }
}
