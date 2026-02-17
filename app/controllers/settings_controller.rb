class SettingsController < ApplicationController
  before_action :authenticate_user!

  def show
    @integration = current_user.bank_integrations.find_or_initialize_by(provider: "monobank")
  end

  def update
    @integration = current_user.bank_integrations.find_or_initialize_by(provider: "monobank")
    @integration.assign_attributes(integration_params)

    if @integration.save
      SyncBankTransactionsJob.perform_later(@integration.id)
      redirect_to dashboard_path, notice: "Monobank integration saved. Sync started in background."
    else
      render :show, status: :unprocessable_entity
    end
  end

  def sync
    integration = current_user.bank_integrations.find_by(provider: "monobank")

    if integration&.api_token.present?
      SyncBankTransactionsJob.perform_later(integration.id)
      redirect_to settings_path, notice: "Sync started in background."
    else
      redirect_to settings_path, alert: "Add API token first."
    end
  end

  private

  def integration_params
    params.require(:bank_integration).permit(:api_token).merge(provider: "monobank")
  end
end
