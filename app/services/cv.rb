# CV parsing namespace and its error hierarchy.
#
# All parsing failures inherit from Cv::Error, so callers (the job) can rescue a
# single base class and fall back to manual entry.
module Cv
  class Error < StandardError; end

  # The file format can't be read (e.g. legacy binary .doc).
  class UnsupportedFormat < Error; end

  # Text extraction or the LLM extraction step failed.
  class ExtractionError < Error; end
end
