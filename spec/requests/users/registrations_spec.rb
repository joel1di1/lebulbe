require 'rails_helper'

RSpec.describe "Users::Registrations", type: :request do
  describe "POST /users (sign up)" do
    it "creates an account with email, username and password" do
      expect {
        post user_registration_path, params: {
          user: {
            email: "nouvelle@example.com",
            username: "nouvelle",
            password: "motdepasse123",
            password_confirmation: "motdepasse123"
          }
        }
      }.to change(User, :count).by(1)

      expect(response).to redirect_to(root_path)
      expect(User.last).to have_attributes(email: "nouvelle@example.com", username: "nouvelle", role: "user")
    end

    it "rejects a sign up without username" do
      expect {
        post user_registration_path, params: {
          user: {
            email: "nouvelle@example.com",
            username: "",
            password: "motdepasse123",
            password_confirmation: "motdepasse123"
          }
        }
      }.not_to change(User, :count)

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe "GET /users/edit" do
    it "shows the cancel-my-account button for non-creator accounts" do
      user = create(:user)
      sign_in user

      get edit_user_registration_path

      expect(response.body).to include("Supprimer mon compte")
      expect(response.body).not_to include("Les comptes créateurs ne peuvent pas être supprimés")
    end

    it "shows a message instead of the cancel-my-account button for creator accounts" do
      creator = create(:user, :creator)
      create(:creation, user: creator)
      sign_in creator

      get edit_user_registration_path

      expect(response.body).to include("Les comptes créateurs ne peuvent pas être supprimés")
    end
  end

  describe "DELETE /users (cancel my account)" do
    it "destroys a non-creator account" do
      user = create(:user)
      sign_in user

      expect {
        delete user_registration_path
      }.to change(User, :count).by(-1)

      expect(response).to redirect_to(root_path)
    end

    it "blocks self-deletion for creator accounts" do
      creator = create(:user, :creator)
      create(:creation, user: creator)
      sign_in creator

      expect {
        delete user_registration_path
      }.not_to change(User, :count)

      expect(response).to redirect_to(edit_user_registration_path)
    end
  end
end
