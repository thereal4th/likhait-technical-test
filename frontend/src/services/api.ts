/**
 * API service for communicating with the backend
 */

import { Category, Expense, ExpenseFormData } from "../types";

const API_BASE_URL = "http://localhost:3000/api";

interface ExpensePayload {
  description?: string;
  amount?: string;
  category_id?: number;
  date?: string;
}

async function getErrorMessage(
  response: Response,
  fallbackMessage: string,
): Promise<string> {
  try {
    const data = await response.json();

    if (Array.isArray(data.errors) && data.errors.length > 0) {
      return data.errors.join(", ");
    }
  } catch {
    //empty catch block to handle JSON parsing errors 
  }

  return fallbackMessage;
}

async function findCategoryIdByName(categoryName: string): Promise<number> {
  const categories = await fetchCategories();
  const category = categories.find((c) => c.name === categoryName);

  if(!category){
    throw new Error(`Category with name ${categoryName} does not exist`);
  }
  return category.id;
}

/**
 * Fetch all expenses
 */
export async function fetchExpenses(): Promise<Expense[]> {
  const response = await fetch(`${API_BASE_URL}/expenses`);
  if (!response.ok) {
    throw new Error(await getErrorMessage(response, "Failed to fetch expenses"));
  }
  return response.json();
}

/**
 * Fetch expenses for a specific year and month
 */
export async function getExpenses(
  year: number,
  month: number,
): Promise<Expense[]> {
  const response = await fetch(
    `${API_BASE_URL}/expenses?year=${year}&month=${month}`,
  );

  if (!response.ok) {
    throw new Error(await getErrorMessage(response, "Failed to fetch expenses"));
  }

  return response.json();
}

/**
 * Fetch all categories
 */
export async function fetchCategories(): Promise<
  Category[]
> {
  const response = await fetch(`${API_BASE_URL}/categories`);
  if (!response.ok) {
    throw new Error("Failed to fetch categories");
  }
  return response.json();
}

/**
 * Create a new category
 */

export async function createCategory(name: string): Promise<Category> {
  const response = await fetch(`${API_BASE_URL}/categories`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
    },
    body: JSON.stringify({ category: { name } }),
  });

  if (!response.ok) {
    throw new Error(await getErrorMessage(response, "Failed to create category"));
  }

  return response.json();
}

/**
 * Create a new expense
 */
export async function createExpense(data: ExpenseFormData): Promise<Expense> {
  // Convert category name to category_id
  const categories = await fetchCategories();
  const category = categories.find((c) => c.name === data.category);

  const expenseData = {
    description: data.description,
    amount: data.amount,
    category_id: category?.id,
    date: data.date,
  };

  const response = await fetch(`${API_BASE_URL}/expenses`, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
    },
    body: JSON.stringify({ expense: expenseData }),
  });

  if (!response.ok) {
    throw new Error("Failed to create expense");
  }

  return response.json();
}

/**
 * Update an existing expense
 */
export async function updateExpense(
  id: number,
  data: Partial<ExpenseFormData>,
): Promise<Expense> {
  const expenseData: ExpensePayload = {};

  if (data.description !== undefined) {
    expenseData.description = data.description;
  }

  if (data.amount !== undefined) {
    expenseData.amount = data.amount;
  }

  if (data.date !== undefined) {
    expenseData.date = data.date;
  }

  if (data.category !== undefined) {
    expenseData.category_id = await findCategoryIdByName(data.category);
  }

  const response = await fetch(`${API_BASE_URL}/expenses/${id}`, {
    method: "PUT",
    headers: {
      "Content-Type": "application/json",
    },
    body: JSON.stringify({ expense: expenseData }),
  });

  if (!response.ok) {
    throw new Error(await getErrorMessage(response, "Failed to update expense"));
  }

  return response.json();
}

/**
 * Delete an expense
 */
export async function deleteExpense(id: number): Promise<void> {
  const response = await fetch(`${API_BASE_URL}/expenses/${id}`, {
    method: "DELETE",
  });

  if (!response.ok) {
    throw new Error(await getErrorMessage(response, "Failed to delete expense"));
  }
}
