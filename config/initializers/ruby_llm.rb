# Structured-output support (RubyLLM::Schema) ships in a companion gem that isn't
# auto-required because it arrives as a dependency.
require "ruby_llm/schema"

RubyLLM.configure do |config|
  config.anthropic_api_key = ENV.fetch("ANTHROPIC_API_KEY", nil)
  config.request_timeout = 120
end
