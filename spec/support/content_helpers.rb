module ContentHelpers
  def published_content(title: "Vidéo publiée")
    content = create(:content, status: "ready", title: title)
    content.thematiques << create(:thematique)
    content.update!(status: "published")
    content
  end
end

RSpec.configure do |config|
  config.include ContentHelpers
end
