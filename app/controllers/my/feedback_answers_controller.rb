class My::FeedbackAnswersController < My::BaseController
  rate_limit to: 20, within: 1.hour, only: :create, by: -> { current_user&.id }, with: -> { redirect_to new_my_feedback_answer_path, alert: t("my.feedbacks.create.too_many") }

  def new
    @form = FeedbackAnswersForm.new(user: current_user)
  end

  def create
    @form = FeedbackAnswersForm.new(user: current_user, answers: answers_params.to_h)

    if @form.save
      redirect_to account_home_path, status: :see_other, notice: t("my.feedbacks.create.thanks")
    else
      render :new, status: :unprocessable_content
    end
  end

  private

  def answers_params = params.expect(feedback_answers: Feedback::QUESTIONS.fetch(current_user.audience))
end
