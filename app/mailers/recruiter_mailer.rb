class RecruiterMailer < ApplicationMailer
  def candidate_completed(profile)
    @profile = profile
    recipient = ENV.fetch("RECRUITER_EMAIL", "recruitment@dentlink.example")
    mail(to: recipient, subject: "New candidate profile: #{profile.display_name}")
  end
end
