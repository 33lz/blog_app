module Admin
  class UsersController < ApplicationController
    before_action :authenticate_user!
    before_action :authorize_admin!
    before_action :set_user, only: [:edit, :update, :destroy]
    
    def index
      @users = User.ordered
      @total_users = User.count
      @users_by_role = {
        admin: User.by_role(:admin).count,
        moderator: User.by_role(:moderator).count,
        user: User.by_role(:user).count
      }
    end
    
    def edit
    end
    
    def update
      if @user.update(user_params)
        redirect_to admin_users_path, notice: 'Usuario actualizado exitosamente.'
      else
        render :edit, status: :unprocessable_entity
      end
    end
    
    def destroy
      if @user == current_user
        redirect_to admin_users_path, alert: 'No puedes eliminar tu propia cuenta.'
        return
      end
      
      @user.destroy
      redirect_to admin_users_path, notice: 'Usuario eliminado exitosamente.'
    end
    
    private
    
    def set_user
      @user = User.find(params[:id])
    end
    
    def user_params
      params.require(:user).permit(:email, :role)
    end
    
    def authorize_admin!
      unless current_user&.admin? || current_user&.moderator?
        redirect_to root_path, alert: 'No tienes permisos para acceder a esta sección.'
      end
    end
  end
end
