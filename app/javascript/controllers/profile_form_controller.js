import { Controller } from "@hotwired/stimulus"

// Conditional review-form logic:
//  - job function drives BIG registration, average daily revenue, and which
//    skill group is shown
//  - employment type drives salary vs percentage
export default class extends Controller {
  static targets = [
    "jobFunction", "bigSection", "revenueSection",
    "salarySection", "percentageSection", "skillGroup", "employmentType"
  ]

  connect() {
    this.applyJobFunction()
    this.applyEmployment()
  }

  jobFunctionChanged() { this.applyJobFunction() }
  employmentChanged() { this.applyEmployment() }

  applyJobFunction() {
    const option = this.jobFunctionTarget.options[this.jobFunctionTarget.selectedIndex]
    const requiresBig = option && option.dataset.requiresBig === "true"
    const clinical = option && option.dataset.clinical === "true"
    const groupId = option ? option.dataset.skillGroup : null

    this.toggle(this.bigSectionTargets, requiresBig)
    this.toggle(this.revenueSectionTargets, clinical)
    this.skillGroupTargets.forEach((el) => {
      el.style.display = el.dataset.groupId === groupId ? "block" : "none"
    })
  }

  applyEmployment() {
    const keys = this.employmentTypeTargets.filter((el) => el.checked).map((el) => el.dataset.key)
    this.toggle(this.salarySectionTargets, keys.includes("employed"))
    this.toggle(this.percentageSectionTargets,
      keys.includes("self_employed") || keys.includes("percentage_based"))
  }

  toggle(targets, show) {
    targets.forEach((el) => { el.style.display = show ? "block" : "none" })
  }
}
