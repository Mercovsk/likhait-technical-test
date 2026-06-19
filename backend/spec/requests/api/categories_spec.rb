require 'rails_helper'

RSpec.describe "Api::Categories", type: :request do
  describe "GET /api/categories" do
    let!(:food) { Category.create!(name: "Food") }
    let!(:transport) { Category.create!(name: "Transport") }
    let!(:supplies) { Category.create!(name: "Supplies") }

    it "returns all categories" do
      get "/api/categories"

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json.length).to eq(3)
      expect(json.map { |c| c["name"] }).to include("Food", "Transport", "Supplies")
    end

    it "returns categories in alphabetical order" do
      get "/api/categories"

      json = JSON.parse(response.body)
      expect(json.map { |c| c["name"] }).to eq([ "Food", "Supplies", "Transport" ])
    end
  end

  describe "POST /api/categories" do
    context "with valid parameters" do
      let(:valid_params) { { category: { name: "Entertainment" } } }

      it "creates a new Category and returns a 201 status" do
        expect {
          post "/api/categories", params:valid_params
        }.to change(Category, :count).by(1)

        expect(response).to have_http_status(:created)

        json = JSON.parse(response.body)
        expect(json["name"]).to eq("Entertainment")
      end
    end

    context "with invalid parameters" do
      let(:invalid_params) { { category: { name: "" } } }

      it "does not create a Category and returns a 422 status" do
        expect {
          post "/api/categories", params: invalid_params
        }.not_to change(Category, :count)

        expect(response).to have_http_status(:unprocessable_content)

        json = JSON.parse(response.body)
        expect(json).to have_key("errors")
      end
    end
  end

  describe "PUT /api/categories/:id" do
    let!(:existing_category) { Category.create!(name: "Utilities") }

    context "with valid parameters" do
      it "updates the category and return a 200 status" do
        put "/api/categories/#{existing_category.id}", params: { category: { name: "Bills & Utilities" } }

        expect(response).to have_http_status(:ok)

        existing_category.reload
        expect(existing_category.name).to eq("Bills & Utilities")
      end
    end

    context "with invalid parameters" do
      it "leaves record unchanged and returns a 422 status" do
        put "/api/categories/#{existing_category.id}", params: { category: { name: "" } }

        expect(response).to have_http_status(:unprocessable_content)

        existing_category.reload
        expect(existing_category.name).to eq("Utilities")
      end
    end
  end

  describe "DELETE /api/categories/:id" do
    let!(:target_category) { Category.create!(name: "To Be Deleted") }

    it "destroy the requested category and return a 204 status" do
      expect {
        delete "/api/categories/#{target_category.id}"
      }.to change(Category, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end
  end
end
