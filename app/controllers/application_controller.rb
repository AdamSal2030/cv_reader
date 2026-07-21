class ApplicationController < ActionController::Base
  include Authentication
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern

  # Changes to the importmap will invalidate the etag for HTML responses
  stale_when_importmap_changes

  private

  # The signed-in candidate's profile, created lazily on first onboarding step.
  def current_candidate_profile
    @current_candidate_profile ||= Current.user.candidate_profile || Current.user.create_candidate_profile!
  end
end
