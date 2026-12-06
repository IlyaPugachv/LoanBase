# frozen_string_literal: true

require "json"

module SecretsLoader
  module_function

  def load
    secrets_path = File.expand_path("../secrets.json", __dir__)
    return unless File.exist?(secrets_path)

    secrets = JSON.parse(File.read(secrets_path))
    secrets.each do |key, value|
      next if value.nil? || value.to_s.strip.empty?
      next if ENV.key?(key)

      ENV[key] = value
    end

    set_p8_from_disk
  rescue JSON::ParserError => e
    message = "Could not parse secrets.json: #{e.message}"
    if defined?(UI)
      UI.user_error!(message)
    else
      raise message
    end
  end

  def set_p8_from_disk
    key_id = ENV["APPSTORE_KEY_ID"]
    return unless key_id
    return unless ENV["APPSTORE_P8"].to_s.empty?

    preferred = File.expand_path("../AuthKey_#{key_id}.p8", __dir__)
    candidates = [preferred] + Dir.glob(File.expand_path("../*.p8", __dir__))

    path = candidates.find { |candidate| File.exist?(candidate) }
    return unless path

    ENV["APPSTORE_P8"] = File.read(path)
  end
end

SecretsLoader.load
