class DashboardController < ApplicationController
  before_action :authenticate_user!
  before_action :require_bank_integration!

  def show
    integration = current_user.bank_integrations.find_by(provider: "monobank")
    SyncBankTransactionsJob.perform_later(integration.id) if integration.last_synced_at.nil? || integration.last_synced_at < 6.hours.ago

    @from = 1.month.ago.beginning_of_day
    @to = Time.current
    @transactions = scoped_transactions(@from, @to)

    @income_total = @transactions.where("amount_cents > 0").sum(:amount_cents).to_f / 100
    @expense_total = @transactions.where("amount_cents < 0").sum(:amount_cents).abs.to_f / 100

    @daily_flow = @transactions.group_by_day(:occurred_at).sum(:amount_cents).transform_values { |value| (value.to_f / 100).round(2) }
    @expenses_by_category = @transactions.where("amount_cents < 0").group(:description).sum(:amount_cents).transform_values(&:abs).transform_values { |value| (value.to_f / 100).round(2) }
  end

  private

  def scoped_transactions(from, to)
    current_user.bank_transactions.where(occurred_at: from..to)
  end

  def require_bank_integration!
    integration = current_user.bank_integrations.find_by(provider: "monobank")
    return if integration&.api_token.present?

    redirect_to settings_path, alert: "Connect your Monobank account to see stats."
  end
end
