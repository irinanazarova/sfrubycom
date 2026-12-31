class PagesController < ApplicationController
  include GuestCached

  def about
    @startups_count = Company.listed_startups.count
    @conference_videos_count = Video.conference_videos.count
    @jobs_count = Job.listed.count
  end

  def ruby_vs_python
    @report = BenchmarkReport.ruby_vs_python
  end

  def why_ruby
    @report = BenchmarkReport.ruby_vs_python
  end

  def contact
  end

  def host
    @hosts = Company.most_hosting_first.with_attached_logo
  end

  def scholarship
  end

  def privacy
  end

  def code_of_conduct
  end
end
