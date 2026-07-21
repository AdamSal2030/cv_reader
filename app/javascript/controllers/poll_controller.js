import { Controller } from "@hotwired/stimulus"

// Reloads the page on an interval — used on the CV processing screen to check
// whether the background parse job has finished.
export default class extends Controller {
  static values = { interval: { type: Number, default: 2500 } }

  connect() {
    this.timer = setTimeout(() => {
      window.location.reload()
    }, this.intervalValue)
  }

  disconnect() {
    clearTimeout(this.timer)
  }
}
