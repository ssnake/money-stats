require "json"
require "net/http"

module BankAdapters
  class MonobankClient < BaseClient
    API_BASE = "https://api.monobank.ua"

    def initialize(api_token:)
      @api_token = api_token
    end

    def primary_account_id
      accounts.first&.fetch("id", nil)
    end

    def fetch_transactions(from:, to:, account_id: nil)
      selected_account_id = account_id.presence || primary_account_id
      raise "No Monobank account found" if selected_account_id.blank?

      downloader = Mono::Stats::Downloader.new(api_token: @api_token, account_id: selected_account_id)
      statements = downloader.fetch(from:, to:)

      raise statements["errorDescription"] if statements.is_a?(Hash) && statements["errorDescription"]

      [statements || [], selected_account_id]
    end

    private

    def accounts
      @accounts ||= begin
        response = perform_get("/personal/client-info")
        raise response["errorDescription"] if response["errorDescription"]

        response.fetch("accounts", [])
      end
    end

    def perform_get(path)
      uri = URI("#{API_BASE}#{path}")
      request = Net::HTTP::Get.new(uri)
      request["X-Token"] = @api_token

      response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) { |http| http.request(request) }

      JSON.parse(response.body)
    end
  end
end
