class SyncBankTransactionsJob < ApplicationJob
  queue_as :default

  def perform(bank_integration_id)
    integration = BankIntegration.find(bank_integration_id)
    BankIntegrations::SyncService.new(integration: integration).call
  rescue StandardError => e
    Rails.logger.error("SyncBankTransactionsJob failed for integration=#{bank_integration_id}: #{e.class} #{e.message}")
    raise
  end
end
