class RepositoriesSyncJob < ApplicationJob
  queue_as :default

  def perform
    Repository.sync(Post.all.flat_map { it.document.repository_names }.uniq(&:downcase))
  end
end
