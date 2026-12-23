class My::FeedbacksController < My::BaseController
  rate_limit to: 20, within: 1.hour, only: :create, by: -> { current_user&.id }, with: -> { redirect_to new_my_feedback_path, alert: t("my.feedbacks.create.too_many") }

  def new
    @feedback = Feedback.new(kind: "problem", page: params[:page])
  end

  def create
    @feedback = current_user.feedbacks.new(params.expect(feedback: %i[kind message page]))

    if @feedback.save
      redirect_to account_home_path, status: :see_other, notice: t(".thanks")
    else
      render :new, status: :unprocessable_content
    end
  end
end
