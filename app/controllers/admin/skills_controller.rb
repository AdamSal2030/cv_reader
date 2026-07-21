module Admin
  class SkillsController < BaseController
    # How many candidates have each skill — the recruiter's skill overview.
    def index
      @skills = Skill.left_joins(:candidate_skills)
                     .group("skills.id")
                     .select("skills.*, COUNT(candidate_skills.id) AS candidates_count")
                     .order("COUNT(candidate_skills.id) DESC, skills.name")
    end
  end
end
