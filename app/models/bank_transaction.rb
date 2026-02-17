class BankTransaction < ApplicationRecord
  belongs_to :user
  belongs_to :bank_integration

  validates :external_id, presence: true, uniqueness: { scope: :bank_integration_id }
  validates :amount_cents, :occurred_at, presence: true

  scope :expenses, -> { where("amount_cents < 0") }
  scope :income, -> { where("amount_cents > 0") }
end
