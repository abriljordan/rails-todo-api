class Todo < ApplicationRecord
  belongs_to :user

  validates :title, presence: true
  validates :completed, inclusion: { in: [true, false] }

  before_validation :set_default_completed

  private

  def set_default_completed
    self.completed = false if completed.nil?
  end
end
