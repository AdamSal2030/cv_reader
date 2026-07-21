import { Controller } from "@hotwired/stimulus"

// Add/remove repeater for nested records (education, work experience).
export default class extends Controller {
  static targets = ["items", "template"]

  add() {
    const html = this.templateTarget.innerHTML.replace(/NEW_RECORD/g, new Date().getTime().toString())
    this.itemsTarget.insertAdjacentHTML("beforeend", html)
  }

  remove(event) {
    const item = event.target.closest("[data-nested-form-target='item']")
    if (!item) return

    const destroyField = item.querySelector("input[name*='_destroy']")
    const persisted = item.querySelector("input[name*='[id]']")

    if (destroyField && persisted) {
      // Existing record — mark for deletion and hide it.
      destroyField.value = "1"
      item.style.display = "none"
    } else {
      // Newly added record — just remove it from the DOM.
      item.remove()
    }
  }
}
