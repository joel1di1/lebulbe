class ProfilesController < ApplicationController
  def show
    @user = User.find_by!(username: params[:username])

    # The public view of a creator's profile *is* their Création (§ Grands principes).
    return unless @user.creator? && @user.creation.present?

    redirect_to creation_path(@user.creation.slug)
  end
end
