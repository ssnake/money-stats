class ReportsController < ApplicationController
  before_action :authenticate_user!
  before_action :require_bank_integration!

  def show
    @from = parse_date(params[:from]) || 3.months.ago.to_date
    @to = parse_date(params[:to]) || Date.current
    @transactions = current_user.bank_transactions.where(occurred_at: @from.beginning_of_day..@to.end_of_day)

    @daily_expenses = @transactions.where("amount_cents < 0").group_by_day(:occurred_at).sum(:amount_cents).transform_values(&:abs).transform_values { |value| (value.to_f / 100).round(2) }
    @daily_income = @transactions.where("amount_cents > 0").group_by_day(:occurred_at).sum(:amount_cents).transform_values { |value| (value.to_f / 100).round(2) }
    @categories = @transactions.where("amount_cents < 0").group(:description).sum(:amount_cents).transform_values(&:abs).transform_values { |value| (value.to_f / 100).round(2) }
  end

  private

  def parse_date(value)
    Date.parse(value)
  rescue ArgumentError, TypeError
    nil
  end

  def require_bank_integration!
    integration = current_user.bank_integrations.find_by(provider: "monobank")
    return if integration&.api_token.present?

    redirect_to settings_path, alert: "Connect your Monobank account to see reports."
  end
end
