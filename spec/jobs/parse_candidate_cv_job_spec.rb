require "rails_helper"

RSpec.describe ParseCandidateCvJob, type: :job do
  let(:profile) { create(:candidate_profile) }
  let(:document) do
    doc = profile.candidate_documents.new
    doc.file.attach(io: StringIO.new("%PDF-1.4 dummy"), filename: "cv.pdf", content_type: "application/pdf")
    doc.save!
    doc
  end

  it "parses, stores the raw extraction, and moves to review on success" do
    allow(Cv::TextExtractor).to receive(:call).and_return("cv text")
    allow(Cv::Extractor).to receive(:call).and_return({ "first_name" => "Anke" })
    allow(Cv::ProfileMapper).to receive(:call)

    described_class.perform_now(document.id)

    document.reload
    expect(document).to be_parsing_status_completed
    expect(document.raw_extraction).to eq({ "first_name" => "Anke" })
    expect(document.parsed_at).to be_present
    expect(profile.reload).to be_onboarding_status_reviewing
  end

  it "marks failed but still lets the candidate continue on a parse error" do
    allow(Cv::TextExtractor).to receive(:call).and_raise(Cv::UnsupportedFormat, "legacy .doc")

    described_class.perform_now(document.id)

    document.reload
    expect(document).to be_parsing_status_failed
    expect(document.parse_error).to eq("legacy .doc")
    expect(profile.reload).to be_onboarding_status_reviewing
  end
end
