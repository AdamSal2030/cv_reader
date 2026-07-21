class CandidateProfilesController < ApplicationController
  def edit
    @candidate_profile = current_candidate_profile
  end

  def update
    @candidate_profile = current_candidate_profile
    # TODO (Module 4): permit and persist the full sectioned review form,
    # with completion-context validations before marking onboarding complete.
    redirect_to edit_candidate_profile_path, notice: "Saved."
  end
end
