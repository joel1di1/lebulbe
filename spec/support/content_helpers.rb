module ContentHelpers
  def published_content(title: "Vidéo publiée", creation: nil)
    attributes = { status: "ready", title: title }
    attributes[:creation] = creation if creation

    content = create(:content, **attributes)
    content.thematiques << create(:thematique)
    content.update!(status: "published")
    content
  end
end

RSpec.configure do |config|
  config.include ContentHelpers
end
