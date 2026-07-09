class Category < ApplicationRecord
before_validation :normalize_name

  has_many :expenses, dependent: :destroy

  validates :name, presence: true, uniqueness: {case_sensitive: false}, length: { maximum: 100 }

  private

  def normalize_name
    self.name = name.to_s.strip.squeeze(" ")
  end
end


