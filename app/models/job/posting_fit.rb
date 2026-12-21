module Job::PostingFit
  ENGINEERING_TITLE = /engineer|developer|\bswe\b|architect|programmer|tech(?:nical)? lead|\bcto\b/i
  NOT_BUILDING_TITLE = /security|director|\bvp\b|head of|product manager|(?<!lead |engineering )manager(?!,? (?:software )?engineering)|support|\bqa\b|quality|\btest|sales|solutions|machine learning|\bml\b|data scien|recruit/i
  RUBY_OR_RAILS = /\bruby\b|\brails\b|\bror\b/i
  RUBY_WORD = /\bruby\b/i
  RAILS_FRAMEWORK = /(?<!payment |payments |stablecoin |fiat-only |banking |money )\brails\b|\bror\b/i
  CALIFORNIA = /\b(?:CA|California|San Francisco|SF|Bay Area|Oakland|Berkeley|Palo Alto|Mountain View|San Jose|Sunnyvale|Menlo Park|Redwood City|San Mateo|Los Angeles|San Diego|Santa Monica|Irvine)\b/i
  UNITED_STATES = /\b(?:US|USA|U\.S\.|United States|North America|Americas)\b/i
  ABROAD = /canada|mexico|brazil|argentina|colombia|latam|latin america|united kingdom|\buk\b|london|europe|emea|apac|india|germany|berlin|ireland|dublin|poland|spain|portugal|netherlands|amsterdam|france|paris|australia|singapore|japan|philippines|toronto|vancouver|montr[eé]al|israel|hungary|budapest|estonia|tallinn/i
  REMOTE = /remote/i

  module_function

  def fits?(posting) = engineering_title?(posting.title) && in_scope_location?(posting.location) && (RUBY_OR_RAILS.match?(posting.title) || rails_codebase?(posting.text))

  def engineering_title?(title) = ENGINEERING_TITLE.match?(title) && !NOT_BUILDING_TITLE.match?(title)

  def in_scope_location?(location) = CALIFORNIA.match?(location) || (REMOTE.match?(location) && (UNITED_STATES.match?(location) || !ABROAD.match?(location)))

  def rails_codebase?(text) = RAILS_FRAMEWORK.match?(text) || text.scan(RUBY_WORD).size > 1
end
