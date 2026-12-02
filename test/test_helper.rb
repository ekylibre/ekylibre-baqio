require 'vcr'
require('dotenv')

# TODO: Files under app/integration/** are not load in test.
# Reorganise folder structure and module
Dir.glob(EkylibreBaqio::Engine.root.join('app', 'integrations', '**', '*.rb')).sort.each do |file|
  require file
end

Dotenv.load(File.join(EkylibreBaqio::Engine.root, '.env'))

# No cassette was recorded: the tests of the API calls only run with a Baqio
# test account given in the environment (API_KEY, API_PASSWORD, API_SECRET,
# API_URL), otherwise no request leaves the tests
BAQIO_LIVE_TESTS = ENV['API_KEY'].present? unless defined?(BAQIO_LIVE_TESTS)

VCR.configure do |config|
  config.allow_http_connections_when_no_cassette = false
  config.cassette_library_dir = File.expand_path('cassettes', __dir__)
  config.hook_into :webmock
  config.default_cassette_options = { record: BAQIO_LIVE_TESTS ? :once : :none }
  config.ignore_request { ENV['DISABLE_VCR'] }
  config.ignore_localhost = true
end
