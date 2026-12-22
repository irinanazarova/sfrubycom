module GithubUrl
  REPOSITORY = %r{\Ahttps://(?:www\.)?github\.com/(?<name>[\w.-]+/[\w.-]+?)(?:\.git)?/?\z}
  PAGES_WITHOUT_REPOSITORIES = %w[apps collections features marketplace orgs settings sponsors topics users].freeze

  def self.repository_name(url)
    name = REPOSITORY.match(url)&.[](:name)
    name unless name.nil? || PAGES_WITHOUT_REPOSITORIES.include?(name.split("/").first)
  end

  def self.for_repository(name) = "https://github.com/#{name}"
end
