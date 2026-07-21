class InvitationMailer < ApplicationMailer
  def invite(user)
    @user = user
    @url = edit_invitation_url(user.generate_token_for(:invitation))
    mail(to: user.email_address, subject: "You've been invited to join DentLink")
  end
end
