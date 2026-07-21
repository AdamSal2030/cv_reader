module Admin
  # Base for the recruiter/admin area. Access is gated by a simple admin check —
  # no authorization gem needed at this scale, just a namespaced before_action.
  class BaseController < ApplicationController
    before_action :require_admin

    private

    def require_admin
      return if Current.user&.admin?

      redirect_to root_path, alert: "You are not authorized to view that page."
    end
  end
end
