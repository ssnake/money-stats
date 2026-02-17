module BankIntegrations
  class SyncService
    def initialize(integration:)
      @integration = integration
      @user = integration.user
    end

    def call
      from = (@integration.last_synced_at || 90.days.ago).to_time
      to = Time.current

      statements, account_id = adapter.fetch_transactions(from:, to:, account_id: @integration.account_id)

      BankTransaction.transaction do
        statements.each { |item| upsert_transaction(item) }
        @integration.update!(last_synced_at: to, account_id: account_id)
      end

      statements.size
    end

    private

    def adapter
      @adapter ||= case @integration.provider
                   when "monobank"
                     BankAdapters::MonobankClient.new(api_token: @integration.api_token)
                   else
                     raise "Unsupported provider: #{@integration.provider}"
                   end
    end

    def upsert_transaction(item)
      external_id = item["id"].presence || fallback_external_id(item)
      transaction = @integration.bank_transactions.find_or_initialize_by(external_id: external_id)

      transaction.assign_attributes(
        user: @user,
        amount_cents: item.fetch("amount", 0),
        balance_cents: item["balance"],
        currency_code: item["currencyCode"].to_s,
        mcc: item["mcc"],
        description: item["description"].presence || "Uncategorized",
        occurred_at: Time.at(item.fetch("time", Time.current.to_i)).in_time_zone,
        direction: item.fetch("amount", 0).negative? ? "expense" : "income",
        raw_data: item
      )

      transaction.save!
    end

    def fallback_external_id(item)
      [item["time"], item["description"], item["amount"], item["mcc"]].join("-")
    end
  end
end
