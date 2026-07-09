require 'rails_helper'

RSpec.describe "Api::Expenses", type: :request do
  let!(:food_category) { Category.create!(name: "Food") }
  let!(:transport_category) { Category.create!(name: "Transport") }

  describe "GET /api/expenses" do
    let!(:older_expense) do
      Expense.create!(
        description: "Lunch",
        amount: 100.00,
        category: food_category,
        date: Date.new(2026, 7, 1),
        created_at: Time.zone.local(2026, 7, 8, 10, 0, 0)
      )
    end

    let!(:newer_expense) do
      Expense.create!(
        description: "Taxi",
        amount: 50.00,
        category: transport_category,
        date: Date.new(2026, 7, 8),
        created_at: Time.zone.local(2026, 7, 1, 10, 0, 0)
      )
    end

    let!(:same_date_later_created_expense) do
      Expense.create!(
        description: "Coffee",
        amount: 25.00,
        category: food_category,
        date: Date.new(2026, 7, 8),
        created_at: Time.zone.local(2026, 7, 8, 12, 0, 0)
      )
    end

    it "returns all expenses with category information" do
      get "/api/expenses"

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json.length).to eq(3)
      expect(json.first).to include("category")
    end

    it "returns expenses in descending order by expense date" do
      get "/api/expenses"

      json = JSON.parse(response.body)
      expect(json.map { |expense| expense["id"]}).to eq(
        [
          same_date_later_created_expense.id,
          newer_expense.id,
          older_expense.id
        ])
    end

    it "filters expenses by selected expense year and month" do
      Expense.create!(
        description: "January receipt entered in February",
        amount: 200.00,
        category: food_category,
        date: Date.new(2026, 1, 31),
        created_at: Time.zone.local(2026, 2, 1, 15, 30, 0) #time object
      )

      get "/api/expenses", params: { year: 2026, month: 1 }

      json = JSON.parse(response.body)

      expect(json.length).to eq(1)
      expect(json.first["description"]).to eq("January receipt entered in February")
      expect(json.first["date"]).to eq("2026-01-31")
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
        expect(json["amount"]).to eq(150.5) #expect float instead of str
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
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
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
        }.to change(Expense, :count).by(1)

        expect(response).to have_http_status(:created)
      end

      it "rejects future dates" do
        invalid_params = {
          expense: {
            description: "Future expense",
            amount: 100.00,
            category_id: food_category.id,
            date: Date.current + 1.day
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.not_to change(Expense, :count)

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["errors"]).to include("Date cannot be in the future")
      end

      it "rejects missing dates" do
        invalid_params = {
          expense: {
            description: "Missing date",
            amount: 100.00,
            category_id: food_category.id,
            date: nil
          }
        }

        expect {
          post "/api/expenses", params: invalid_params, as: :json
        }.not_to change(Expense, :count)

        expect(response).to have_http_status(:unprocessable_entity)
        json = JSON.parse(response.body)
        expect(json["errors"]).to include("Date can't be blank")
      end
    end
  end

  describe "PUT /api/expenses/:id" do
    let!(:expense) do
      Expense.create!(
        description: "Groceries",
        amount: 200.00,
        category: food_category,
        date: Date.current
      )
    end

    it "updates an expense with today's date" do
      put "/api/expenses/#{expense.id}",
          params: { expense: { date: Date.current } },
          as: :json

      expect(response).to have_http_status(:success)
      json = JSON.parse(response.body)
      expect(json["date"]).to eq(Date.current.to_s)
    end

    it "rejects updates to a future date" do
      put "/api/expenses/#{expense.id}",
          params: { expense: { date: Date.current + 1.day } },
          as: :json

      expect(response).to have_http_status(:unprocessable_entity)
      json = JSON.parse(response.body)
      expect(json["errors"]).to include("Date cannot be in the future")
      expect(expense.reload.date).to eq(Date.current)
    end
  end
end
