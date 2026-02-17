class BankIntegration < ApplicationRecord
  enum :provider, { monobank: "monobank" }, validate: true

  belongs_to :user
  has_many :bank_transactions, dependent: :destroy

  encrypts :api_token

  validates :provider, presence: true
  validates :api_token, presence: true
end
