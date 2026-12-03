namespace :checks do
  desc "Send a test email to the given address"
  task :send_email, [:email] => [:environment] do |_t, args|
    email = args.fetch(:email)
    body = "Testing the email configuration on #{Date.current} [#{Rails.env}]"

    $stdout.puts "### Sending a test email to #{email}:\n\n#{body}"

    ApplicationMailer.check(email, body).deliver_now
  end
end
