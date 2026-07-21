# Email delivery via Resend's HTTP API (used when RESEND_API_KEY is set — see
# config/environments/production.rb). Goes over HTTPS, so it works on hosts that
# block outbound SMTP ports.
Resend.api_key = ENV["RESEND_API_KEY"] if ENV["RESEND_API_KEY"].present?
