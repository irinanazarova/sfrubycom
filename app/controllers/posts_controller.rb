class PostsController < ApplicationController
  include StarsRepositories
  include GuestCached

  def index
    @posts = Post.published.newest_first
  end

  def show
    @post = authorized_scope(Post.includes(:author)).find_by!(slug: params[:slug])
    @document = @post.document
    @author_sprite = @post.author.latest_sprite
    @repositories = Repository.where(full_name: @document.repository_names).index_by { it.full_name.downcase }
    @videos = Video.where(youtube_id: @document.clips.map(&:youtube_id)).includes(chapters: {talk: {speakers: [:person, :company]}}).index_by(&:youtube_id)
  end

  def rss
    @posts = Post.published.newest_first.includes(:author)
  end

  private

  def markdown_twin? = super || action_name == "show"
end
