module BankAdapters
  class BaseClient
    def fetch_transactions(from:, to:, account_id: nil)
      raise NotImplementedError
    end

    def primary_account_id
      raise NotImplementedError
    end
  end
end
