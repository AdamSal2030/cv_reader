require "net/http"

# Runs when a candidate finishes onboarding: notifies the recruitment team and
# fires an optional webhook (§10).
class OnboardingCompletion
  EVENT = "candidate_onboarding_completed".freeze

  def self.call(profile)
    new(profile).call
  end

  def initialize(profile)
    @profile = profile
  end

  def call
    RecruiterMailer.candidate_completed(@profile).deliver_later
    deliver_webhook
  end

  private

  def deliver_webhook
    url = ENV["ONBOARDING_WEBHOOK_URL"].presence
    return unless url

    Net::HTTP.post(URI(url), payload.to_json, "Content-Type" => "application/json")
  rescue StandardError => e
    Rails.logger.warn("#{EVENT} webhook failed: #{e.message}")
  end

  def payload
    {
      event: EVENT,
      candidate: {
        id: @profile.id,
        name: @profile.display_name,
        email: @profile.email,
        job_function: @profile.job_function&.name
      }
    }
  end
end
