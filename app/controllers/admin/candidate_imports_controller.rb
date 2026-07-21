require "csv"

module Admin
  # Bulk-invite candidates from a CSV with columns:
  # email, first_name, last_name, city, job_function_key
  class CandidateImportsController < BaseController
    def new
    end

    def create
      file = params[:file]
      return redirect_to(new_admin_candidate_import_path, alert: "Please choose a CSV file.") if file.blank?

      results = import(file)
      redirect_to admin_candidates_path, notice: summary(results)
    end

    private

    def import(file)
      CSV.parse(file.read, headers: true).map do |row|
        CandidateInvite.call(
          email: row["email"],
          attributes: {
            first_name: row["first_name"], last_name: row["last_name"],
            city: row["city"], job_function_key: row["job_function_key"]
          }
        )
      end
    rescue CSV::MalformedCSVError
      []
    end

    def summary(results)
      invited = results.count(&:created)
      skipped = results.reject(&:created)
      message = "Invited #{invited} #{'candidate'.pluralize(invited)}."
      message += " Skipped #{skipped.size}: #{skipped.map(&:email).join(', ')}." if skipped.any?
      message
    end
  end
end
