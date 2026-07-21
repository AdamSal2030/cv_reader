module Admin
  class CandidatesController < BaseController
    def index
      @candidates = filtered_candidates.includes(:user, :job_function).order(updated_at: :desc)
    end

    def show
      @candidate = CandidateProfile.includes(:job_function, :skills, :languages, :regions,
                                             :employment_types, :educations, :work_experiences)
                                   .find(params[:id])
    end

    def new
    end

    # Recruiters edit their own private internal notes about a candidate.
    def update
      candidate = CandidateProfile.find(params[:id])
      candidate.update!(params.require(:candidate_profile).permit(:internal_notes))
      redirect_to admin_candidate_path(candidate), notice: "Internal notes saved."
    end

    def create
      result = CandidateInvite.call(email: params[:email], attributes: candidate_attributes)

      if result.created
        redirect_to admin_candidates_path, notice: "Invitation sent to #{result.email}."
      else
        redirect_to new_admin_candidate_path, alert: "Could not invite candidate: #{result.error}."
      end
    end

    private

    def candidate_attributes
      params.permit(:first_name, :last_name, :city, :job_function_key).to_h.symbolize_keys
    end

    def filtered_candidates
      scope = CandidateProfile.all
      scope = scope.where(job_function_id: params[:job_function_id]) if params[:job_function_id].present?
      scope = scope.where(onboarding_status: params[:status]) if params[:status].present?
      scope = by_skill(scope)
      scope = by_region(scope)
      by_query(scope)
    end

    def by_skill(scope)
      return scope if params[:skill_id].blank?

      scope.joins(:candidate_skills).where(candidate_skills: { skill_id: params[:skill_id] }).distinct
    end

    def by_region(scope)
      return scope if params[:region_id].blank?

      scope.joins(:candidate_regions).where(candidate_regions: { region_id: params[:region_id] }).distinct
    end

    def by_query(scope)
      return scope if params[:q].blank?

      term = "%#{params[:q]}%"
      scope.where("first_name ILIKE :q OR last_name ILIKE :q OR email ILIKE :q OR city ILIKE :q", q: term)
    end
  end
end
