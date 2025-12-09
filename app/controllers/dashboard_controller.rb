class DashboardController < ApplicationController
  before_action :authenticate_user!
  
  def index
    authorize! :read, :dashboard
    
    @user_articles = current_user.articles.recent
    
    if current_user.admin?
      # Estadísticas completas para administradores
      @total_articles = Article.count
      @total_users = User.count
      @recent_users = User.ordered.limit(5)
      @users_by_role = {
        admin: User.by_role(:admin).count,
        moderator: User.by_role(:moderator).count,
        user: User.by_role(:user).count
      }
      @recent_articles = Article.includes(:user).recent.limit(10)
      
    elsif current_user.moderator?
      # Estadísticas limitadas para moderadores
      @total_articles = Article.count
      @total_users = User.count
      @recent_articles = Article.includes(:user).recent.limit(10)
      @pending_moderation = Article.recent.limit(5)
      
    else
      # Solo estadísticas personales para usuarios
      @my_articles_count = current_user.articles.count
    end
  end
end
