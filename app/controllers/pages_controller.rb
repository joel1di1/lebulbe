class PagesController < ApplicationController
  def home
  end

  def concept
  end

  def evenements
  end

  def mentions_legales
  end

  def confidentialite
  end

  def recherche
    @query = params[:q]
  end
end
