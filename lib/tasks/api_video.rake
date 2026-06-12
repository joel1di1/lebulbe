namespace :api_video do
  desc "Re-pointe le webhook DEV api.video vers le tunnel ngrok courant"
  task sync_dev_webhook: :environment do
    ngrok_url = begin
      tunnels = JSON.parse(Net::HTTP.get(URI("http://127.0.0.1:4040/api/tunnels"))).fetch("tunnels")
      tunnels.find { |t| t["proto"] == "https" }&.fetch("public_url")
    rescue Errno::ECONNREFUSED
      nil
    end
    abort "Aucun tunnel ngrok détecté (ngrok tourne-t-il ? `ngrok http 3000`)" if ngrok_url.nil?

    provider = VideoProvider.new
    dev_webhook = provider.list_webhooks.find { |w| w["url"].include?("env=DEV") }
    abort "Aucun webhook DEV (URL contenant `env=DEV`) sur le compte api.video" if dev_webhook.nil?

    target_url = "#{ngrok_url}/webhooks/api_video?env=DEV"
    if dev_webhook["url"] == target_url
      puts "Webhook DEV déjà à jour : #{target_url}"
    else
      provider.update_webhook(dev_webhook["webhookId"], url: target_url)
      puts "Webhook DEV #{dev_webhook['webhookId']} re-pointé vers #{target_url}"
    end
  end
end
