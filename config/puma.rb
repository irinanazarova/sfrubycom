threads_count = ENV.fetch("RAILS_MAX_THREADS", 3)
threads threads_count, threads_count

port ENV.fetch("PORT", 3000)

plugin :tmp_restart

if ENV["SOLID_QUEUE_IN_PUMA"]
  plugin :solid_queue

  single do
    solid_queue_mode :async
  end
end

plugin :litestream if defined?(BackupConfig) && BackupConfig.configured?

pidfile ENV["PIDFILE"] if ENV["PIDFILE"]
