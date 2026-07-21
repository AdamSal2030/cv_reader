require "rails_helper"

RSpec.describe Cv::Extractor do
  it "raises a clear error when the API key is missing" do
    allow(RubyLLM.config).to receive(:anthropic_api_key).and_return(nil)
    expect { described_class.call("some text") }.to raise_error(Cv::ExtractionError, /ANTHROPIC_API_KEY/)
  end

  context "with a configured key" do
    let(:chat) { instance_double(RubyLLM::Chat) }

    before do
      allow(RubyLLM.config).to receive(:anthropic_api_key).and_return("test-key")
      allow(RubyLLM).to receive(:chat).and_return(chat)
      allow(chat).to receive(:with_schema).and_return(chat)
      allow(chat).to receive(:with_instructions).and_return(chat)
    end

    def stub_response(content)
      allow(chat).to receive(:ask).and_return(instance_double(RubyLLM::Message, content: content))
    end

    it "returns the structured hash from schema-enforced output" do
      stub_response({ "first_name" => "Anke", "skills" => [ "Scaling" ] })
      result = described_class.call("cv")
      expect(result["first_name"]).to eq("Anke")
      expect(result["skills"]).to eq([ "Scaling" ])
    end

    it "parses a JSON string if the model returns text" do
      stub_response('{"first_name":"Anke"}')
      expect(described_class.call("cv")).to eq({ "first_name" => "Anke" })
    end

    it "strips markdown code fences from a text response" do
      stub_response("```json\n{\"a\":1}\n```")
      expect(described_class.call("cv")).to eq({ "a" => 1 })
    end

    it "raises when a text response contains no JSON" do
      stub_response("Sorry, I couldn't find any data.")
      expect { described_class.call("cv") }.to raise_error(Cv::ExtractionError)
    end
  end
end
