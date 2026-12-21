class NewsController < ApplicationController
  def index
    @feed = NewsItem::Feed.new(NewsItem.includes(:reactions), filters: params.permit(*NewsItem::Feed::PARAMS).to_h)
  end

  def rss
    @items = NewsItem.newest_first.to_a
  end
end
