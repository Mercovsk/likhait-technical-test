# spec/models/expense_spec.rb
require 'rails_helper'

RSpec.describe Expense, type: :model do
  describe "Validations" do
    let(:food_utilities_category) { Category.create!(name: "Food & Utilities") }
    it "is valid when date is today or in the past" do
      expense = Expense.new(description: "Coffee", amount: 5.50, category: food_utilities_category, date: Date.current)
      expect(expense).to be_valid
    end

    it "is invalid when date is set to a future calendar date" do
      future_expense = Expense.new(description: "Future Flight", amount: 300.0, category: food_utilities_category, date: Date.current + 2.days)
      
      expect(future_expense).not_to be_valid
      expect(future_expense.errors[:date]).to include("can't be in the future")
    end
  end
end