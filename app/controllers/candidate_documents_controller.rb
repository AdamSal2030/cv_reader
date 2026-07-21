class CandidateDocumentsController < ApplicationController
  def new
    @document = CandidateDocument.new
  end

  def create
    @document = current_candidate_profile.candidate_documents.new(document_params)

    unless consent_given?
      @document.errors.add(:base, "Please agree to the consent statement before uploading.")
      return render :new, status: :unprocessable_entity
    end

    if @document.save
      current_candidate_profile.update!(consent: true, onboarding_status: :parsing)
      ParseCandidateCvJob.perform_later(@document.id)
      redirect_to candidate_document_path(@document)
    else
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @document = current_candidate_profile.candidate_documents.find(params[:id])
  end

  private

  def document_params
    params.require(:candidate_document).permit(:file)
  end

  def consent_given?
    params[:consent] == "1"
  end
end
