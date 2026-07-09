require 'rails_helper'

RSpec.describe Category, type: :model do
  it "is valid with a unique name" do
    category = Category.new(name: "Groceries")

    expect(category).to be_valid
  end

  it "requires a name" do
    category = Category.new(name: "")

    expect(category).not_to be_valid
    expect(category.errors[:name]).to include("can't be blank")
  end

  it "limits names to 100 characters" do
    category = Category.new(name: "A" * 101)

    expect(category).not_to be_valid
    expect(category.errors[:name]).to include("is too long (maximum is 100 characters)")
  end

  it "prevents duplicate names regardless of case" do
    Category.create!(name: "Food")

    duplicate = Category.new(name: "food")

    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:name]).to include("has already been taken")
  end

  it "normalizes extra whitespace before validation" do
    category = Category.create!(name: "  Household   Supplies  ")

    expect(category.name).to eq("Household Supplies")
  end
end