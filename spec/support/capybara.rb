require "capybara/rspec"

Capybara.register_driver :headless_chrome do |app|
  options = Selenium::WebDriver::Chrome::Options.new
  options.add_argument("--headless=new")
  options.add_argument("--disable-gpu")
  options.add_argument("--no-sandbox")
  options.add_argument("--window-size=1400,1400")
  options.add_preference("profile.content_settings.exceptions.clipboard", { "*" => { "setting" => 1 } })

  Capybara::Selenium::Driver.new(app, browser: :chrome, options: options)
end

Capybara.javascript_driver = :headless_chrome
Capybara.default_max_wait_time = 5

RSpec.configure do |config|
  config.include Devise::Test::IntegrationHelpers, type: :system
  config.include Warden::Test::Helpers, type: :system

  config.before(:each, type: :system) do
    Warden.test_mode!
    driven_by :rack_test
  end

  config.before(:each, type: :system, js: true) do
    driven_by :headless_chrome
  end

  config.after(:each, type: :system) do |example|
    if example.exception && Capybara.current_driver == :headless_chrome
      FileUtils.mkdir_p(Rails.root.join("tmp/screenshots"))
      filename = "#{example.full_description.parameterize}-#{Time.now.to_i}.png"
      page.save_screenshot(Rails.root.join("tmp/screenshots", filename))
    end

    Warden.test_reset!
  end
end
