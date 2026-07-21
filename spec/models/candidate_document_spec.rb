require "rails_helper"

RSpec.describe CandidateDocument, type: :model do
  let(:profile) { create(:candidate_profile) }

  def document_with(filename:, content_type:, io: StringIO.new("%PDF-1.4 dummy"))
    doc = profile.candidate_documents.new
    doc.file.attach(io: io, filename: filename, content_type: content_type)
    doc
  end

  it { is_expected.to belong_to(:candidate_profile) }

  describe "file validation" do
    it "accepts a PDF" do
      expect(document_with(filename: "cv.pdf", content_type: "application/pdf")).to be_valid
    end

    it "accepts a DOCX" do
      docx = "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
      expect(document_with(filename: "cv.docx", content_type: docx)).to be_valid
    end

    it "requires a file" do
      doc = profile.candidate_documents.new
      expect(doc).not_to be_valid
      expect(doc.errors[:file]).to include("is required")
    end

    it "rejects an unsupported type" do
      doc = document_with(filename: "cv.txt", content_type: "text/plain",
                          io: StringIO.new("just plain text, not a CV"))
      expect(doc).not_to be_valid
      expect(doc.errors[:file].join).to match(/PDF, DOC, or DOCX/)
    end

    it "rejects files larger than the configured max" do
      allow(CandidateDocument).to receive(:max_file_size).and_return(5)
      doc = document_with(filename: "cv.pdf", content_type: "application/pdf",
                          io: StringIO.new("this is definitely more than five bytes"))
      expect(doc).not_to be_valid
      expect(doc.errors[:file].join).to match(/smaller than/)
    end
  end

  it "captures file metadata on save" do
    doc = document_with(filename: "resume.pdf", content_type: "application/pdf")
    doc.save!
    expect(doc.original_filename).to eq("resume.pdf")
    expect(doc.content_type).to eq("application/pdf")
    expect(doc.file_size).to be_positive
  end
end
