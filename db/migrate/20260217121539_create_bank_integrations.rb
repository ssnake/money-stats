class CreateBankIntegrations < ActiveRecord::Migration[8.0]
  def change
    create_table :bank_integrations do |t|
      t.references :user, null: false, foreign_key: true
      t.string :provider, null: false
      t.string :api_token, null: false
      t.datetime :last_synced_at
      t.string :account_id
      t.jsonb :metadata, null: false, default: {}

      t.timestamps
    end

    add_index :bank_integrations, [:user_id, :provider], unique: true
  end
end
