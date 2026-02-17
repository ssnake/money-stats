class User < ApplicationRecord
  devise :database_authenticatable, :rememberable, :validatable,
         :omniauthable, omniauth_providers: [:google_oauth2]

  has_many :bank_integrations, dependent: :destroy
  has_many :bank_transactions, dependent: :destroy

  def self.from_omniauth(auth)
    user = find_by(provider: auth.provider, uid: auth.uid) || find_by(email: auth.info.email) || new

    user.email = auth.info.email
    user.provider = auth.provider
    user.uid = auth.uid
    user.password = Devise.friendly_token[0, 20] if user.encrypted_password.blank?
    user.save!
    user
  end
end
