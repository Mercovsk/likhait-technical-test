require 'rails_helper'

RSpec.describe "Api::Expenses", type: :request do
  let!(:food_category) { Category.create!(name: "Food") }
  let!(:transport_category) { Category.create!(name: "Transport") }

  describe "GET /api/expenses" do
  let!(:expense1) { Expense.create!(description: "Lunch", amount: 100.00, category: food_category, date: Date.new(2025, 1, 1)) }
  let!(:expense2) { Expense.create!(description: "Taxi", amount: 50.00, category: transport_category, date: Date.today) }

    it "returns all expenses with category information" do
      get "/api/expenses"

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json.length).to eq(2)
    end

    it "returns expenses in descending order by date" do
      get "/api/expenses"

      json = JSON.parse(response.body)
      expect(json.first["id"]).to eq(expense2.id)
      expect(json.last["id"]).to eq(expense1.id)
    end
  end

  describe "POST /api/expenses" do
    context "with valid parameters" do
      let(:valid_params) do
        {
          expense: {
            description: "Team Lunch",
            amount: 150.50,
            category_id: food_category.id,
            date: Date.today
          }
        }
      end

      it "creates a new expense" do
        expect {
          post "/api/expenses", params: valid_params, as: :json
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
        json = JSON.parse(response.body)
        expect(json["description"]).to eq("Team Lunch")
        expect(json["amount"]).to eq(150.5)
      end
    end

    context "with invalid parameters" do
      it "with negative amounts" do
        invalid_params = {
          expense: {
            description: "Invalid expense",
            amount: -100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.not_to change(Expense, :count)

        expect(response).to have_http_status(:unprocessable_content)

        json = JSON.parse(response.body)
        expect(json).to have_key("errors")
      end

      it "with empty descriptions" do
        invalid_params = {
          expense: {
            description: "",
            amount: 100.00,
            category_id: food_category.id,
            date: Date.today
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.not_to change(Expense, :count)

        expect(response).to have_http_status(:unprocessable_content)

        json = JSON.parse(response.body)
        expect(json).to have_key("errors")
        
      end
    end
  end

  describe "PUT /api/expenses/:id" do
    let!(:existing_expense) { Expense.create!(description: "Dinner", amount: 45.00, category: food_category, date: Date.today) }

    context "with valid parameters" do
      it "updates the expense details and return a 200 status" do
        put "/api/expenses/#{existing_expense.id}",
        params: {
          expense: {
            description: "Client Dinner",
            amount: 120.00
          }
        },
        as: :json

      expect(response).to have_http_status(:ok)

      existing_expense.reload
      expect(existing_expense.description).to eq("Client Dinner")
      expect(existing_expense.amount).to eq(120.00)
      end
    end

    context "with invalid parameters" do
      it "refuses to update with a blank description and returns a 422 status" do
        put "/api/expenses/#{existing_expense.id}",
        params: {
          expense: {
            description: "",
            amount: -120.00
          }
        },
        as: :json

        expect(response).to have_http_status(:unprocessable_content)

        existing_expense.reload
        expect(existing_expense.description).to eq("Dinner")
      end
    end
  end

  describe "DELETE /api/expenses/:id" do
    let!(:existing_expense) { Expense.create!(description: "Accidental Charge", amount: 10.00, category: food_category, date: Date.today) }

    it "destroys the specified expense and returns a 204 status" do
      expect {
        delete "/api/expenses/#{existing_expense.id}"
      }.to change(Expense, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end
end
