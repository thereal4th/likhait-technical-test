require 'rails_helper'

RSpec.describe Expense, type: :model do
    let(:category) { Category.create(name: "Food") }
    let(:future_date) { Date.current + 1.day }
    let(:past_date) { Date.current - 1.day }

    it "is valid with today's date" do
        expense = Expense.new(
            description: "Lunch",
            amount: 100.00,
            category: category,
            date: Date.current
        )
    expect(expense).to be_valid
    end

    it "is valid with past date" do
        expense = Expense.new(
            description: "Dinner",
            amount: 50.00,
            category: category,
            date: past_date
        )
    expect(expense).to be_valid
    end
    it "is invalid with future date" do
        expense = Expense.new(
            description: "Brunch",
            amount: 75.00,
            category: category,
            date: future_date
        )
    expect(expense).not_to be_valid
    end

    it "requires a date" do
        expense = Expense.new(
            description: "Snack",
            amount: 20.00,
            category: category,
            date: nil
        )
    expect(expense).not_to be_valid
    end
end
