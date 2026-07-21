class InvitationsController < ApplicationController
  allow_unauthenticated_access
  before_action :set_user_by_token

  def edit
  end

  def update
    if @user.update(params.permit(:password, :password_confirmation))
      start_new_session_for @user
      redirect_to edit_candidate_profile_path,
                  notice: "Welcome to DentLink. Your account is ready — complete your profile below."
    else
      redirect_to edit_invitation_path(params[:token]),
                  alert: "Passwords didn't match or were too short (minimum 8 characters)."
    end
  end

  private

  def set_user_by_token
    @user = User.find_by_token_for!(:invitation, params[:token])
  rescue ActiveSupport::MessageVerifier::InvalidSignature, ActiveRecord::RecordNotFound
    redirect_to new_session_path, alert: "This invitation link is invalid or has expired."
  end
end
