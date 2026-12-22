require "rails_helper"

describe HerbExt::SerialCompilation do
  let(:handler) { ReActionView::Template::Handlers::Herb }
  let(:sources) { Rails.root.glob("app/views/{pages,shared,layouts}/*.html.erb").to_h { [it.to_s, it.read] } }
  let(:compile) do
    ->((path, source)) { handler.call(Struct.new(:identifier, :short_identifier, :format).new(path, path, :html), source) }
  end

  it "keeps the scoped styles of templates that several requests compile at once" do
    one_by_one = sources.map(&compile)
    at_once = sources.map { |template| Thread.new { compile.call(template) } }.map(&:value)

    expect(one_by_one.join).to include("data-herb-scope-")
    expect(sources.keys.zip(at_once, one_by_one).reject { |_, parallel, serial| parallel == serial }.map(&:first)).to be_empty
  end
end
