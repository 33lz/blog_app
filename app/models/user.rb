class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable
  
  enum :role, { user: 0, moderator: 1, admin: 2 }
         
  has_many :articles, dependent: :destroy
  
  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :role, presence: true
  
  # Scopes
  scope :ordered, -> { order(created_at: :desc) }
  scope :by_role, ->(role) { where(role: role) }
  
  # Helper methods
  def can_manage_users?
    admin?
  end
  
  def role_name
    role.capitalize
  end
end
