class SignupSuccessNotificationJob < ApplicationJob
  queue_as :default

  def perform(user_id, role)
    user = User.find_by(id: user_id)
    return unless user

    UserMailer.signup_success(user, role).deliver_now
  end
end
