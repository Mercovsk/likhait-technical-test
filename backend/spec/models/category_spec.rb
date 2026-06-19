require 'rails_helper'

RSpec.describe Category, type: :model do
    let(:valid_attributes) { { name: "Utilities" } }

    describe "Validations" do
        it "is valid with a valid name" do
            category = Category.new(valid_attributres)
            expect(category).to be_valid
        end

        it "is invalid without a name" do
            category = Category.new(name: nil)
            expect(category).not_to be_valid
            expect(category.errors[:name]).to include("can't be blank")
        end

        it "is invalid if the name exceeds 100 characters" do
            long_name = "A" * 101
            category = Category.new(name: long_name)
            expect(category).not_to be_valid
            expect(category.errors[:name]).to include("is too long (maximum is 100 characters)")
        end

        it "is invalid with a duplicate name (case-insensitive)" do
            Category.create(name: "Food")

            duplicate_category = Category.new(name: "Food")
            expect(duplicate_category).not_to be_valid
            expect(duplicate_category.errors[:name]).to include("has already been taken")
        end
    end
end
