class CreateBankTransactions < ActiveRecord::Migration[8.0]
  def change
    create_table :bank_transactions do |t|
      t.references :user, null: false, foreign_key: true
      t.references :bank_integration, null: false, foreign_key: true
      t.string :external_id, null: false
      t.integer :amount_cents, null: false
      t.string :currency_code
      t.integer :mcc
      t.string :description
      t.datetime :occurred_at, null: false
      t.string :direction
      t.integer :balance_cents
      t.jsonb :raw_data, null: false, default: {}

      t.timestamps
    end

    add_index :bank_transactions, [:bank_integration_id, :external_id], unique: true
    add_index :bank_transactions, :occurred_at
  end
end
