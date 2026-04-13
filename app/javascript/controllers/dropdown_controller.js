import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static targets = ["button", "menu", "caret"]
  static values = {
    open: { type: Boolean, default: false }
  }

  connect() {
    this.boundCloseOnOutsideClick = this.closeOnOutsideClick.bind(this)
    this.boundCloseOnEscape = this.closeOnEscape.bind(this)
    this.boundCloseFromPeer = this.closeFromPeer.bind(this)

    document.addEventListener("click", this.boundCloseOnOutsideClick)
    document.addEventListener("keydown", this.boundCloseOnEscape)
    window.addEventListener("dropdown:open", this.boundCloseFromPeer)

    this.render()
  }

  disconnect() {
    document.removeEventListener("click", this.boundCloseOnOutsideClick)
    document.removeEventListener("keydown", this.boundCloseOnEscape)
    window.removeEventListener("dropdown:open", this.boundCloseFromPeer)
  }

  toggle(event) {
    event.preventDefault()
    event.stopPropagation()

    if (this.openValue) {
      this.openValue = false
    } else {
      window.dispatchEvent(new CustomEvent("dropdown:open", { detail: { source: this.element } }))
      this.openValue = true
    }

    this.render()
  }

  close() {
    if (!this.openValue) return

    this.openValue = false
    this.render()
  }

  closeOnOutsideClick(event) {
    if (this.element.contains(event.target)) return

    this.close()
  }

  closeOnEscape(event) {
    if (event.key !== "Escape") return

    this.close()
  }

  closeFromPeer(event) {
    if (event.detail.source === this.element) return

    this.close()
  }

  render() {
    this.buttonTarget.setAttribute("aria-expanded", String(this.openValue))
    this.menuTarget.classList.toggle("hidden", !this.openValue)
    this.caretTarget.classList.toggle("rotate-180", this.openValue)
  }
}
