# End-to-End Customer Shopping Trends Analysis

An end-to-end retail analytics project analyzing **3,900 customer transactions** across demographics, product categories, shipping preferences, discounts, and subscription behavior using **Python (pandas & SQLAlchemy)**, **PostgreSQL**, and **Power BI**.

![Customer Behavior Dashboard](images/Dashboard.png)

---

## Business Problem Statement

A leading retail company wants to better understand its customers' shopping behavior to improve sales, customer satisfaction, and long-term loyalty across demographics, product categories, and sales channels.

**Overarching Business Question:**
> *"How can the company leverage consumer shopping data to identify trends, improve customer engagement, and optimize marketing and product strategies?"*

---

## Dataset Overview & Schema

- **Source:** [Customer Shopping Trends Dataset (Kaggle)](https://www.kaggle.com/datasets/iamsouravbanerjee/customer-shopping-trends-dataset)
- **Local File:** `customer_shopping_behavior.csv`
- **Size:** **3,900 rows × 18 original columns** (19 columns after preprocessing & feature engineering)
- **Missing Data:** 37 missing values in `Review Rating` (imputed using category-wise median ratings)
- **Key Summary Metrics:**
  - **Total Customers:** 3,900 (`3.9K`)
  - **Total Revenue:** \$233,081
  - **Average Purchase Amount:** \$59.76 (range: \$20 – \$100)
  - **Average Review Rating:** 3.75 (range: 2.5 – 5.0)
  - **Average Previous Purchases:** 25.35 (range: 1 – 50)

### Raw Dataset Schema (18 Columns)

| # | Column Name | Standardized Name (`snake_case`) | Data Type | Description |
|---:|---|---|---:|---|
| 1 | `Customer ID` | `customer_id` | `int64` | Unique identifier for each customer (`1`–`3900`) |
| 2 | `Age` | `age` | `int64` | Customer age in years (`18`–`70`) |
| 3 | `Gender` | `gender` | `str` | Customer gender (`Male`: 2,652; `Female`: 1,248) |
| 4 | `Item Purchased` | `item_purchased` | `str` | Specific product purchased (25 unique items) |
| 5 | `Category` | `category` | `str` | Product category (`Clothing`, `Accessories`, `Footwear`, `Outerwear`) |
| 6 | `Purchase Amount (USD)` | `purchase_amount` | `int64` | Transaction spend in USD (`20`–`100`) |
| 7 | `Location` | `location` | `str` | US state where the purchase occurred (50 states) |
| 8 | `Size` | `size` | `str` | Product size (`S`, `M`, `L`, `XL`) |
| 9 | `Color` | `color` | `str` | Product color (25 unique colors) |
| 10 | `Season` | `season` | `str` | Season of purchase (`Spring`, `Summer`, `Fall`, `Winter`) |
| 11 | `Review Rating` | `review_rating` | `float64` | Customer product rating (`2.5`–`5.0`; 37 nulls imputed by category median) |
| 12 | `Subscription Status` | `subscription_status` | `str` | Whether the customer has an active subscription (`Yes` / `No`) |
| 13 | `Shipping Type` | `shipping_type` | `str` | Delivery method (`Standard`, `Express`, `Free Shipping`, `Next Day Air`, `2-Day Shipping`, `Store Pickup`) |
| 14 | `Discount Applied` | `discount_applied` | `str` | Whether a discount was applied (`Yes` / `No`) |
| 15 | `Promo Code Used` | `promo_code_used` | `str` | Whether a promo code was used (`Yes` / `No`) — *dropped after verifying 100% redundancy with `discount_applied`* |
| 16 | `Previous Purchases` | `previous_purchases` | `int64` | Number of prior purchases by the customer (`1`–`50`) |
| 17 | `Payment Method` | `payment_method` | `str` | Payment method used (`PayPal`, `Credit Card`, `Debit Card`, `Cash`, `Venmo`, `Bank Transfer`) |
| 18 | `Frequency of Purchases` | `frequency_of_purchases` | `str` | Purchase cadence (`Weekly`, `Bi-Weekly`, `Fortnightly`, `Monthly`, `Quarterly`, `Every 3 Months`, `Annually`) |

### Engineered Features (in `Customer_Shopping_Behaviour.ipynb`)

| Feature Name | Derivation | Purpose |
|---|---|---|
| `age_group` | Quartile binning via `pd.qcut(df['age'], q=4, labels=['Young Adult', 'Adult', 'Middle-aged', 'Senior'])` | Enables demographic revenue and volume comparisons across balanced age brackets |
| `purchase_frequency_days` | Mapped from `frequency_of_purchases` (`Weekly`: 7, `Fortnightly`/`Bi-Weekly`: 14, `Monthly`: 30, `Quarterly`/`Every 3 Months`: 90, `Annually`: 365) | Quantifies purchase cadence in days for numerical analysis |

---

## Project Architecture & Workflow

1. **Data Preparation, Feature Engineering & EDA (Python — `Customer_Shopping_Behaviour.ipynb`)**
   - Loaded `customer_shopping_behavior.csv` using `pandas` and inspected structure/summary statistics (`df.info()`, `df.describe(include='all')`, `df.isnull().sum()`).
   - Imputed 37 missing `Review Rating` values using the **median rating per `Category`** to prevent outlier bias.
   - Standardized all column names to `snake_case` and renamed `purchase_amount_(usd)` to `purchase_amount`.
   - Engineered `age_group` and `purchase_frequency_days`, verified `(df['discount_applied'] == df['promo_code_used']).all()` is `True`, and dropped redundant `promo_code_used`.
   - Loaded the cleaned 19-column DataFrame into PostgreSQL (`customer_behavior` database, `customer` table) via `SQLAlchemy` and `psycopg2`.

2. **Business Data Analysis (SQL — `Queries.sql`)**
   - Executed 10 structured PostgreSQL queries on the `customer` table covering revenue drivers, discount sensitivity, product ratings, shipping behavior, subscription economics, customer loyalty segmentation, and demographic contribution.

3. **Interactive Dashboard & Visualization (Power BI — `Customer Behavior.pbix`)**
   - Built an interactive **Customer Behavior Dashboard** featuring KPI cards (`3.9K` customers, `$59.76` average purchase amount, `3.75` average review rating), subscription split (`27% Yes` / `73% No`), category revenue and sales breakdowns, age-group revenue and sales charts, and interactive slicers for **Subscription Status**, **Gender**, **Category**, and **Shipping Type**.

4. **Executive Report & Presentation**
   - Documented complete methodology, SQL query outputs, dashboard visuals, and business recommendations in `Customer Shopping Behavior Analysis.pdf` and `Customer-Shopping-Behavior-Analysis.pptx`.

---

## Key Business Questions Answered (SQL & Analysis Findings)

All findings below are extracted directly from the PostgreSQL query executions in `Queries.sql` and `Customer Shopping Behavior Analysis.pdf`:

1. **Q1. Total revenue generated by male vs. female customers:**
   - **Male:** **\$157,890** (67.74% of total revenue)
   - **Female:** **\$75,191** (32.26% of total revenue)
   - *Insight:* Male customers generate more than double the total revenue of female customers in this dataset.

2. **Q2. Customers who used a discount but still spent at least the average purchase amount:**
   - **839 customers** applied a discount (`discount_applied = 'Yes'`) and still spent **≥ \$59.76** (overall average purchase amount).
   - *Insight:* Discount promotions do not necessarily erode basket size; a substantial segment of discount users remains high-spending.

3. **Q3. Top 5 products with the highest average review rating:**
   - **Gloves:** `3.86`
   - **Sandals:** `3.84`
   - **Boots:** `3.82`
   - **Hat:** `3.80`
   - **Skirt:** `3.78`

4. **Q4. Comparison of average Purchase Amounts between Standard and Express Shipping:**
   - **Express Shipping:** **\$60.48**
   - **Standard Shipping:** **\$58.46**
   - *Insight:* Express shipping users spend **\$2.02 (~3.5%) more** per order on average than Standard shipping users.

5. **Q5. Spend comparison between subscribed and non-subscribed customers:**
   - **Subscribed (`Yes`):** **1,053** customers (27%) | Avg Spend: **\$59.49** | Total Revenue: **\$62,645.00**
   - **Non-Subscribed (`No`):** **2,847** customers (73%) | Avg Spend: **\$59.87** | Total Revenue: **\$170,436.00**
   - *Insight:* Non-subscribers generate higher total revenue due to a larger customer base, while average spend per transaction is nearly identical across both groups.

6. **Q6. Top 5 products with the highest percentage of purchases with discounts applied:**
   - **Hat:** `50.00%`
   - **Sneakers:** `49.66%`
   - **Coat:** `49.07%`
   - **Sweater:** `48.17%`
   - **Pants:** `47.37%`

7. **Q7. Customer segmentation into New, Returning, and Loyal based on previous purchases:**
   - **Loyal** (`> 10` previous purchases): **3,116** customers (`79.9%`)
   - **Returning** (`2–10` previous purchases): **701** customers (`18.0%`)
   - **New** (`1` previous purchase): **83** customers (`2.1%`)

8. **Q8. Top 3 most purchased products within each category:**
   - **Accessories:** Jewelry (`171`), Sunglasses (`161`), Belt (`161`)
   - **Clothing:** Blouse (`171`), Pants (`171`), Shirt (`169`)
   - **Footwear:** Sandals (`160`), Shoes (`150`), Sneakers (`145`)
   - **Outerwear:** Jacket (`163`), Coat (`161`) *(and 3rd ranked outerwear item)*

9. **Q9. Subscription likelihood among repeat buyers (`> 5` previous purchases):**
   - **Non-Subscribers (`No`):** **2,518** repeat buyers
   - **Subscribers (`Yes`):** **958** repeat buyers
   - *Insight:* Only **27.6%** (`958 / 3,476`) of repeat buyers are currently subscribed—highlighting a major conversion opportunity.

10. **Q10. Revenue contribution by age group:**
    - **Young Adult:** **\$62,143**
    - **Middle-aged:** **\$59,197**
    - **Adult:** **\$55,978**
    - **Senior:** **\$55,763**

---

## Key Insights & Strategic Recommendations

- **Boost Subscriptions:** Only 27% of all customers (and 27.6% of repeat buyers with >5 purchases) are subscribed. Introduce subscriber-exclusive perks (e.g., free Express shipping, early access to new collections, or member-only bundles) to convert repeat buyers into recurring subscribers.
- **Strengthen Customer Loyalty Programs:** With 79.9% of customers in the *Loyal* tier and 18.0% in *Returning*, implement tiered loyalty rewards and milestone incentives to retain Returning shoppers and accelerate their progression into Loyal advocates.
- **Optimize Discount Policy:** Because nearly half of purchases for items like *Hat* (50.00%), *Sneakers* (49.66%), and *Coat* (49.07%) rely on discounts—yet 839 discount buyers still spend above average—shift from blanket discounting to targeted minimum-spend thresholds and bundle promotions to protect margins.
- **Leverage Product Positioning:** Feature top-rated products (*Gloves*, *Sandals*, *Boots*, *Hat*, *Skirt*) and category leaders (*Jewelry*, *Blouse*, *Pants*, *Sandals*, *Jacket*) prominently in homepage merchandising and seasonal campaigns.
- **Refine Targeted Marketing:** Prioritize **Young Adults** (\$62,143) and **Middle-aged** (\$59,197) segments alongside **Express Shipping** users (\$60.48 avg spend) with tailored product recommendations and upsell offers.

---

## Repository Structure

```text
Customer_Shopping_Behaviour/
├── .gitignore                                # Git ignore rules for Python, OS, and IDE artifacts
├── README.md                                 # Project documentation and analytical findings
├── customer_shopping_behavior.csv            # Raw dataset (3,900 rows, 18 columns)
├── Customer_Shopping_Behaviour.ipynb         # Data cleaning, feature engineering, EDA & PostgreSQL load
├── Queries.sql                               # PostgreSQL business analysis queries (Q1–Q10)
├── Customer Behavior.pbix                    # Interactive Power BI dashboard file
├── Customer Shopping Behavior Analysis.pdf   # Final analytical report with SQL outputs & visuals
├── Customer-Shopping-Behavior-Analysis.pptx  # Executive presentation deck
└── images/
    └── Dashboard.png                         # Exported Power BI dashboard screenshot
```

---

## How to Run

### 1. Python Environment & Data Preparation
1. Ensure Python 3.10+ and PostgreSQL are installed.
2. Install required Python libraries:
   ```bash
   pip install pandas sqlalchemy psycopg2-binary jupyter
   ```
3. Create a PostgreSQL database named `customer_behavior`.
4. Update the PostgreSQL credentials (`username`, `password`, `host`, `port`) in `Customer_Shopping_Behaviour.ipynb` and run all cells to clean the data, engineer features, and load the `customer` table into PostgreSQL.

### 2. SQL Business Analysis
1. Open `Queries.sql` in **pgAdmin**, **DBeaver**, or `psql` connected to the `customer_behavior` database.
2. Execute queries `Q1`–`Q10` to reproduce the analytical tables and metrics.

### 3. Power BI Dashboard
1. Open `Customer Behavior.pbix` in **Power BI Desktop** (Windows).
2. Update the PostgreSQL data source connection if prompted, then click **Refresh** to interact with the live slicers and visuals.
