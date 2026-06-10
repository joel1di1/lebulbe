class CreationsController < ApplicationController
  def show
    @creation = Creation.friendly.find(params[:creation_slug])

    return unless request.path != creation_path(@creation.slug)

    redirect_to creation_path(@creation.slug), status: :moved_permanently
  end
end
