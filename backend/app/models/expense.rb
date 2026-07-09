class Expense < ApplicationRecord
  belongs_to :category

  validates :date, presence: true
  validate :date_cannot_be_in_future

  private
  
  def date_cannot_be_in_future
    
    return if date.blank?
    errors.add(:date, "cannot be in the future") if date > Date.current
  end
end
