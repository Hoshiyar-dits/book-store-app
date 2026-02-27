module Users
  class RegistrationsController < Devise::RegistrationsController
    def create
      begin
        build_resource(sign_up_params.except(:role))
        role = sign_up_params[:role]
        resource.name = fallback_name_for(resource) if resource.name.blank?

        resource.save
        if resource.persisted?
          selected_role = role == "author" ? "author" : "user"

          if role == "author"
            resource.create_author!
          end

          SignupSuccessNotificationJob.perform_later(resource.id, selected_role)

          if resource.active_for_authentication?
            set_flash_message! :notice, :signed_up
            sign_up(resource_name, resource)
            respond_with resource, location: after_sign_up_path_for(resource)
          else
            set_flash_message! :notice, :"signed_up_but_#{resource.inactive_message}"
            expire_data_after_sign_in!
            respond_with resource, location: after_inactive_sign_up_path_for(resource)
          end
        else
          if resource.errors.added?(:email, :taken)
            flash.now[:alert] = "This email is already registered. Please sign in or use a different email."
          end

          clean_up_passwords resource
          set_minimum_password_length
          respond_with resource
        end
      rescue StandardError => e
        handle_exception(e)
      end
    end

    protected

    def sign_up_params
      params.require(:user).permit(:name, :email, :password, :password_confirmation, :role)
    end

    def after_sign_up_path_for(_resource)
      root_path
    end

    def after_inactive_sign_up_path_for(_resource)
      root_path
    end

    def fallback_name_for(user)
      user.email.to_s.split("@").first.to_s.tr("._-", " ").split.map(&:capitalize).join(" ").presence || "User"
    end
  end
end
