class My::AccountsController < My::BaseController
  def show
  end

  def destroy
    return redirect_to(my_account_path, status: :see_other, alert: t(".opened_for_another_account")) unless current_user.id.to_s == params[:user_id]

    current_user.destroy!
    logout_user!
    redirect_to root_path, status: :see_other, notice: t(".deleted")
  end
end
