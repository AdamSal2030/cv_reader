class CandidateProfilesController < ApplicationController
  def edit
    @candidate_profile = current_candidate_profile
  end

  def update
    @candidate_profile = current_candidate_profile
    @candidate_profile.assign_attributes(profile_params)
    @candidate_profile.onboarding_status = :completed if completing?

    if @candidate_profile.save
      sync_skills(@candidate_profile, params.dig(:candidate_profile, :skill_ids))
      OnboardingCompletion.call(@candidate_profile) if completing?
      redirect_to edit_candidate_profile_path, notice: notice_for(@candidate_profile)
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def completing?
    params[:complete] == "1"
  end

  def notice_for(profile)
    profile.onboarding_status_completed? ? "Your profile is complete. Thank you!" : "Progress saved."
  end

  # Skills carry a source/custom_name, so the plain `skill_ids=` setter would drop
  # the parser's custom (free-text) skills. Sync known skills manually and keep them.
  def sync_skills(profile, skill_ids)
    ids = Array(skill_ids).reject(&:blank?).map(&:to_i)
    profile.candidate_skills.where.not(skill_id: nil).where.not(skill_id: ids).destroy_all
    existing = profile.candidate_skills.where(skill_id: ids).pluck(:skill_id)
    (ids - existing).each { |id| profile.candidate_skills.create!(skill_id: id, source: :manual) }
  end

  def profile_params
    params.require(:candidate_profile).permit(
      :first_name, :last_name, :email, :phone, :city, :country,
      :job_function_id, :max_travel_time, :search_status, :reason_for_looking,
      :desired_salary, :desired_percentage, :average_daily_revenue,
      :big_registration_status, :big_number, :years_experience,
      :available_from, :notice_period, :motivation,
      :professional_summary,
      available_days: [], transport_types: [], region_ids: [],
      employment_type_ids: [], language_ids: [],
      educations_attributes: %i[id institution study city_country level start_date end_date _destroy],
      work_experiences_attributes: %i[id job_title company_name responsibilities
                                      start_date end_date current_job _destroy]
    )
  end
end
