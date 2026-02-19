**Role:**
Act as a Senior Ruby on Rails Developer specializing in Application Security and Active Record optimization.

**Goal:**
Create a functional, single-page Proof of Concept (PoC) Ruby on Rails application named "SnowCapCo" that sells winter beanies. The primary purpose of this application is to demonstrate specific usage patterns of Active Record's `pluck` method to debug a Static Application Security Testing (SAST) false positive.

**Application Requirements:**
1.  **Domain:** An e-commerce store selling winter beanies.
2.  **Tech Stack:** Ruby on Rails 7+, SQLite (for simplicity), Standard ERB views.
3.  **Data Model:** A `Product` model with the following attributes:
    * `name` (string)
    * `description` (text)
    * `price` (decimal)
    * `color` (string)
    * `material` (string)
    * `in_stock` (boolean)

**Specific "Pluck" Implementation (Crucial):**
You must implement a specific feature called "Quick Inventory Check" in the `ProductsController` that utilizes `pluck` in three distinct ways to test the scanner's sensitivity.
* **Usage 1 (Standard):** In the `index` action, use `pluck` to retrieve a list of all unique product colors for a dropdown filter.
* **Usage 2 (Chained with Params):** Create a custom action (or private method) that takes a user-supplied `params[:material]` and uses it in a where clause before plucking the price. Example: `Product.where(material: params[:material]).pluck(:price)`.
* **Usage 3 (The Suspect Case):** Create a "Price Sorter" logic where the application grabs IDs using pluck and then passes them into a second query. This "result-in-query" pattern often trips false positives.
    * *Logic:* `cheapest_ids = Product.order(:price).limit(5).pluck(:id)`
    * *Follow-up:* `Product.where(id: cheapest_ids)`

**Deliverables:**
Please generate the code for the following files:
1.  **`db/seeds.rb`**: Create 10 different winter beanies (e.g., "The Slouchy Wool", "The Pom-Pom Beanie") with realistic data.
2.  **`config/routes.rb`**: Standard RESTful routes plus the custom inventory check route.
3.  **`app/controllers/products_controller.rb`**: Include the standard actions and the specific `pluck` usages defined above. Ensure `params` are permitted properly (Strong Parameters).
4.  **`app/views/products/index.html.erb`**: A simple grid displaying the beanies, including a dropdown to filter by material (triggering the pluck logic).
5.  **`app/models/product.rb`**: The model definition with a simple scope validation.

**Constraint:**
Do not over-engineer the frontend (no React/Vue). Keep it plain Rails ERB. Focus heavily on the Controller logic and the Active Record queries.