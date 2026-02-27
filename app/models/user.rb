class User < ApplicationRecord
  devise :database_authenticatable, :registerable, :recoverable, :rememberable, :validatable
  attr_accessor :role

  has_many :reviews, dependent: :destroy
  has_many :review_replies, dependent: :destroy
  has_one :author, dependent: :destroy

  validates :name, presence: true

  def author?
    author.present?
  end
end
