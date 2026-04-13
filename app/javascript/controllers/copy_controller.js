import { Controller } from "@hotwired/stimulus"

export default class extends Controller {
  static values = {
    copiedLabel: String,
    defaultLabel: String,
    text: String
  }

  async copy() {
    try {
      await navigator.clipboard.writeText(this.textValue)
      this.flash(this.copiedLabelValue || "Copied")
    } catch (_error) {
      this.flash("Unable to copy")
    }
  }

  flash(label) {
    const fallback = this.defaultLabelValue || this.element.textContent.trim()
    this.element.textContent = label

    clearTimeout(this.timeout)
    this.timeout = setTimeout(() => {
      this.element.textContent = fallback
    }, 1600)
  }
}
