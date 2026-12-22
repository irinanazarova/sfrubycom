class StarsController < ApplicationController
  include StarsRepositories

  rate_limit to: 30, within: 1.minute, only: :create

  before_action :set_post, only: :create

  def create
    @repository_name = @post.document.repository_names.find { it.casecmp?(params[:repository].to_s) }
    return head(:not_found) unless @repository_name
    return redirect_to(GithubUrl.for_repository(@repository_name), allow_other_host: true) unless GithubConfig.stars_configured?
    return ask_for_permission unless github_connected?

    star(@repository_name)
    @repository = Repository.find_by(full_name: @repository_name)
    respond_to do |format|
      format.turbo_stream
      format.html { redirect_to post_path(@post), status: :see_other }
    end
  rescue Github::Client::Unauthorized
    session.delete(:github_stars_token)
    redirect_to post_path(@post), status: :see_other, alert: t("stars.permission_ended")
  rescue Github::Client::Error => error
    Rails.error.report(error)
    redirect_to post_path(@post), status: :see_other, alert: t("stars.failed")
  end

  def callback
    pending = session.delete(:pending_star)
    return redirect_to(posts_path, alert: t("stars.failed")) unless pending && state_matches?(pending)

    @post = Post.readable_by(current_user).find_by!(slug: pending["post"])
    return redirect_to(post_path(@post), alert: t("stars.declined")) if params[:code].blank?

    session[:github_stars_token] = authorization.token_for(code: params[:code], redirect_uri: stars_callback_url)
    star(pending["repository"])
    redirect_to post_path(@post), notice: t("stars.starred", repository: pending["repository"])
  rescue Github::Authorization::Error, Github::Client::Error => error
    Rails.error.report(error)
    redirect_to posts_path, alert: t("stars.failed")
  end

  private

  def set_post
    @post = Post.readable_by(current_user).find_by!(slug: params[:post_slug])
  end

  def star(repository_name)
    Github::Client.new(token: session[:github_stars_token]).star(repository_name)
    remember_star(repository_name)
  end

  def ask_for_permission
    return redirect_to(post_path(@post), status: :see_other, alert: t("stars.permission_ended")) if request.format.turbo_stream?

    state = SecureRandom.urlsafe_base64
    session[:pending_star] = {"state" => state, "post" => @post.slug, "repository" => @repository_name}
    redirect_to authorization.url(state:, redirect_uri: stars_callback_url), allow_other_host: true, status: :see_other
  end

  def state_matches?(pending) = ActiveSupport::SecurityUtils.secure_compare(pending["state"], params[:state].to_s)

  def authorization = Github::Authorization.new(client_id: GithubConfig.stars_client_id, client_secret: GithubConfig.stars_client_secret)
end
