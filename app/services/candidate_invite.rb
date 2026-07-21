require "securerandom"

# Creates a recruiter-sourced candidate: a User (with a throwaway password so the
# account is valid) + a CandidateProfile, then emails an invitation link the
# candidate uses to set their own password. Idempotent per email.
class CandidateInvite
  Result = Struct.new(:email, :created, :error, keyword_init: true)

  def self.call(email:, attributes: {})
    new(email, attributes).call
  end

  def initialize(email, attributes)
    @email = email.to_s.strip.downcase
    @attributes = attributes.symbolize_keys
  end

  def call
    return Result.new(email: @email, created: false, error: "Email is required") if @email.blank?
    return Result.new(email: @email, created: false, error: "Already exists") if User.exists?(email_address: @email)

    user = User.new(email_address: @email, password: SecureRandom.hex(24))
    return Result.new(email: @email, created: false, error: user.errors.full_messages.to_sentence) unless user.save

    user.create_candidate_profile!(profile_attributes)
    InvitationMailer.invite(user).deliver_later
    Result.new(email: @email, created: true)
  rescue StandardError => e
    Result.new(email: @email, created: false, error: e.message)
  end

  private

  def profile_attributes
    attrs = @attributes.slice(:first_name, :last_name, :city, :country)
    if @attributes[:job_function_key].present?
      attrs[:job_function] = JobFunction.find_by(key: @attributes[:job_function_key])
    end
    attrs.merge(email: @email, onboarding_status: :reviewing)
  end
end
