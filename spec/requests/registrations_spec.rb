require "rails_helper"

RSpec.describe "Registrations", type: :request do
  describe "GET /registration/new" do
    it "renders the sign-up form" do
      get new_registration_path
      expect(response).to have_http_status(:ok)
      expect(response.body).to include("Create your DentLink account")
    end
  end

  describe "POST /registration" do
    let(:valid_params) do
      { user: { email_address: "new@example.com", password: "password123", password_confirmation: "password123" } }
    end

    it "creates a user and signs them in" do
      expect { post registration_path, params: valid_params }.to change(User, :count).by(1)
      expect(response).to redirect_to(root_url)
    end

    it "re-renders the form on invalid input" do
      invalid = { user: { email_address: "bad", password: "x", password_confirmation: "y" } }
      expect { post registration_path, params: invalid }.not_to change(User, :count)
      expect(response).to have_http_status(422)
    end
  end
end
