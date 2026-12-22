module StarsRepositories
  extend ActiveSupport::Concern

  MOST_REMEMBERED_STARS = 40

  included do
    helper_method :github_connected?, :starred?
  end

  private

  def github_connected? = session[:github_stars_token].present?

  def starred?(repository_name) = starred_names.include?(repository_name.downcase)

  def remember_star(repository_name)
    session[:starred_repositories] = (starred_names | [repository_name.downcase]).last(MOST_REMEMBERED_STARS)
  end

  def starred_names = session[:starred_repositories] || []
end
