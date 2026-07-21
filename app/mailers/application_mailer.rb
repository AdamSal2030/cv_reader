class ApplicationMailer < ActionMailer::Base
  default from: ENV.fetch("MAIL_FROM", "DentLink <onboarding@resend.dev>")
  layout "mailer"
end
