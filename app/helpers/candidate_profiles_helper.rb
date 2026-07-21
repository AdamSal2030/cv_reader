module CandidateProfilesHelper
  # Renders the small provenance badge next to a field, per §2 of the PRD.
  def extraction_badge(profile, field)
    case profile.extraction_metadata[field.to_s]
    when "extracted"    then tag.span("Extracted from CV", class: "badge badge-extracted")
    when "please_check" then tag.span("Please check", class: "badge badge-check")
    when "missing"      then tag.span("Missing", class: "badge badge-missing")
    end
  end
end
