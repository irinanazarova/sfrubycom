class BackupConfig < ApplicationConfig
  attr_config :bucket, :access_key_id, :secret_access_key, :endpoint, region: "auto"

  def configured? = [bucket, access_key_id, secret_access_key].all?(&:present?)
end
