class Repository < ApplicationRecord
  FRESH_FOR = 1.day

  validates :full_name, presence: true, uniqueness: true
  validates :stars_count, :synced_at, presence: true

  scope :fresh, ->(now = Time.current) { where(synced_at: (now - FRESH_FOR)..) }

  def self.sync(names, client: Github::Client.new)
    fresh_names = fresh.pluck(:full_name).to_set(&:downcase)
    names.reject { fresh_names.include?(it.downcase) }.each do |name|
      find_or_initialize_by(full_name: name).update_from(client.repository(name))
    rescue Github::Client::NotFound
      next
    rescue Github::Client::RateLimited => error
      break Rails.error.report(error)
    rescue Github::Client::Error => error
      Rails.error.report(error)
    end
  end

  def update_from(github_repository)
    update!(
      stars_count: github_repository.fetch("stargazers_count"),
      description: github_repository["description"],
      language: github_repository["language"],
      synced_at: Time.current
    )
  end
end
