class Avo::PostsController < Avo::ResourcesController
  def create
    super
    sync_repositories
  end

  def update
    super
    sync_repositories
  end

  private

  def sync_repositories
    RepositoriesSyncJob.perform_later if @record&.saved_changes?
  end
end
