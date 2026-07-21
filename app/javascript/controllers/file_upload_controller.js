import { Controller } from "@hotwired/stimulus"

// Drag-and-drop wrapper around a hidden file input: clicking the dropzone opens
// the file picker, dropping a file fills the input, and the filename is shown.
export default class extends Controller {
  static targets = ["input", "dropzone", "prompt"]

  browse(event) {
    // Don't re-trigger when the click originates from the input itself.
    if (event.target !== this.inputTarget) {
      this.inputTarget.click()
    }
  }

  dragover(event) {
    event.preventDefault()
    this.dropzoneTarget.classList.add("dropzone--active")
  }

  dragleave() {
    this.dropzoneTarget.classList.remove("dropzone--active")
  }

  drop(event) {
    event.preventDefault()
    this.dropzoneTarget.classList.remove("dropzone--active")

    if (event.dataTransfer.files.length > 0) {
      this.inputTarget.files = event.dataTransfer.files
      this.selected()
    }
  }

  selected() {
    const file = this.inputTarget.files[0]
    if (file) {
      this.promptTarget.textContent = file.name
    }
  }
}
