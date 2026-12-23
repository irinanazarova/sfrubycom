module ProductReviewsHelper
  def product_totals_in_words(totals, separator: ", ")
    totals.map { |name, count| "#{t("product_review.totals.#{name}")}: #{count}" }.join(separator)
  end
end
