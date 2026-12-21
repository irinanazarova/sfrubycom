namespace :api_tokens do
  desc "Issue an API token for bin/sfruby to an organizer: bin/rails 'api_tokens:issue[ada@example.com,Claude Code on Ada laptop]'"
  task :issue, %i[email name] => :environment do |_task, args|
    user = User.admins.find_by!(email: args.fetch(:email))
    puts ApiToken.create!(user:, name: args.fetch(:name)).plain_token
  end
end
