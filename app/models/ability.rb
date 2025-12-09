class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new

    # Permisos públicos (visitantes no autenticados)
    can :read, Article
    
    return unless user.persisted?

    if user.admin?
      # ADMINISTRADOR - Control total del sistema
      can :manage, :all
      can :access, :admin_panel
      can :manage, User
      can :view_statistics, :all
      
    elsif user.moderator?
      # MODERADOR - Privilegios ampliados
      # Artículos: control completo para moderación
      can :read, Article
      can :create, Article
      can :update, Article      # Puede editar TODOS los artículos
      can :destroy, Article     # Puede eliminar TODOS los artículos (moderación)
      
      # Usuarios: puede ver, editar roles y eliminar usuarios
      can :read, User
      can :update, User         # Puede editar usuarios y cambiar roles
      can :destroy, User        # Puede eliminar usuarios
      
      # Panel de administración: acceso completo
      can :access, :admin_panel
      
      # Dashboard: acceso con estadísticas completas
      can :read, :dashboard
      can :view_statistics, :all
      
      # Perfil propio
      can :manage, User, id: user.id
      
    elsif user.user?
      # USUARIO - Privilegios básicos
      # Artículos: solo gestiona los propios
      can :read, Article
      can :create, Article
      can :update, Article, user_id: user.id
      can :destroy, Article, user_id: user.id
      
      # Dashboard personal
      can :read, :dashboard
      
      # Perfil propio
      can :manage, User, id: user.id
    end
  end
end
