# Superstore Retail Sales Analysis

**Author:** Shivam Kumar  
**Project Type:** Python + SQL + Excel Pipeline Project

## About This Project

I made this project to practice an end-to-end retail analytics workflow using the Sample Superstore dataset. The main goal was to understand where the business is making profit, where it is losing money, and how discounting affects overall performance.

I used Python for cleaning and feature engineering, SQL for business analysis, and Excel for the final dashboard. This is not a machine learning project; it is focused on descriptive analytics and business reporting.

## What I Built

1. **Python notebook**
   - Loads the raw CSV file.
   - Checks shape, missing values, duplicates, negative profit, and discount patterns.
   - Creates new fields such as `Profit_Margin`, `sales_per_unit`, `gross_sales_estimated`, `estimated_discount_amount`, `order_total`, `CLV`, `delivery_days`, `profit_type`, `discount_level`, and `customer_segment`.
   - Exports the cleaned analyst file to `data/Final_superstore.csv`.
   - Exports a MySQL-ready snake_case file to `data/Final_superstore_mysql.csv`.
   - Saves chart images into the `assets/` folder.

2. **SQL analysis**
   - Uses `data/Final_superstore_mysql.csv` imported as a table named `orders`.
   - Answers business questions about customers, discounts, loss-making products, regions, and overall performance.
   - The SQL script is written for MySQL 8.0+ and uses MySQL-friendly column names such as `order_id`, `customer_id`, and `sub_category`.
   - Uses weighted margin calculations such as `SUM(profit) / SUM(sales)` so the margin analysis is more reliable.

3. **Excel dashboard**
   - Uses the final dataset to show sales, profit, margin, discount impact, customer value, product performance, and regional performance.

## Dashboard Preview

![Excel Business Dashboard](assets/dashboard_overview.png)

## Python Visualizations

| Monthly Sales Trend | Profit vs Discount |
| :---: | :---: |
| ![Monthly Sales Trend](assets/monthly_sales_trend.png) | ![Profit vs Discount](assets/profit_vs_discount.png) |

| Profit vs Loss Orders | Worst Loss-Making Sub-Categories |
| :---: | :---: |
| ![Profit vs Loss Orders](assets/profit_vs_loss_orders.png) | ![Worst Performing Sub-categories](assets/loss_by_subcategory_worst_performers.png) |

## Key Results

- The dataset contains **9,994 rows**, **5,009 orders**, and **793 customers**.
- Total sales are **2,297,200.86** and total profit is **286,397.02**.
- Overall weighted profit margin is approximately **12.47%**.
- No-discount orders generated the strongest profit: **320,987.60**.
- High-discount orders produced a total loss of **-76,559.05**.
- Medium-discount orders also produced a total loss of **-58,817.00**.
- The worst loss-making sub-categories are **Binders**, **Tables**, **Machines**, **Bookcases**, and **Chairs**.
- The most profitable region is **West** with profit of **108,418.45**.
- The least profitable region is **Central** with profit of **39,706.36**.

## Business Questions

- Which customer groups create the most value?
- Which products and sub-categories hurt profitability?
- How does discounting affect profit?
- Which regions perform better or worse?
- Where should the business reduce losses first?

## Main Recommendations

- Reduce high and medium discounting where losses are repeated.
- Review Binders, Tables, and Machines first because they create the largest losses.
- Track profit margin along with sales, because high sales do not always mean healthy performance.
- Use customer value segments for more targeted offers instead of broad discounting.
- Review Central region performance because it has the weakest regional profit.

## Project Structure

```text
.
|-- assets/
|   |-- average_profit_margin_by_category.png
|   |-- dashboard_overview.png
|   |-- loss_by_subcategory_worst_performers.png
|   |-- monthly_sales_trend.png
|   |-- profit_vs_discount.png
|   `-- profit_vs_loss_orders.png
|-- dashboard/
|   `-- retail_sales_analytics_dashboard.xlsx
|-- data/
|   |-- Sample - Superstore.csv
|   |-- Final_superstore.csv
|   `-- Final_superstore_mysql.csv
|-- notebooks/
|   `-- superstore_retail_sales_analytics.ipynb
|-- sql/
|   `-- superstore_retail_analytics.sql
|-- .gitignore
|-- LICENSE
|-- README.md
`-- requirements.txt
```

## Data Source and License

- Dataset: Sample Superstore, a fictional retail transaction dataset commonly used for BI and analytics practice.
- Tableau lists Superstore as one of its sample data sources: [Find Good Data Sets - Tableau](https://help.tableau.com/current/pro/desktop/en-us/find_good_datasets.htm).
- A public Kaggle mirror lists a Superstore copy as **CC0: Public Domain**: [Superstore - Kaggle](https://www.kaggle.com/datasets/binib1997/superstore).
- Project code and analysis files are released under the MIT License. See `LICENSE`.

## How To Run

1. Install the Python requirements:

```bash
pip install -r requirements.txt
```

2. Open and run the notebook:

```bash
jupyter notebook notebooks/superstore_retail_sales_analytics.ipynb
```

3. In MySQL, run `sql/superstore_retail_analytics.sql`.

   The script creates the database and table, then imports `data/Final_superstore_mysql.csv` with `LOAD DATA LOCAL INFILE`. If MySQL cannot find the relative path, replace the path in the script with the absolute CSV path on your machine. If local file import is disabled, enable `local_infile` in MySQL or use MySQL Workbench's Table Data Import Wizard with the same CSV.

4. Run the queries in `sql/superstore_retail_analytics.sql`.

5. Open `dashboard/retail_sales_analytics_dashboard.xlsx` in Microsoft Excel to view the dashboard.

## Tools Used

- Python
- pandas
- numpy
- matplotlib
- seaborn
- MySQL
- Microsoft Excel

## Limitations

- `CLV` in this project means historical customer sales value, not predictive lifetime value.
- `estimated_discount_amount` is estimated from net sales and discount rate because the dataset does not provide original pre-discount selling price directly.
- The Excel dashboard is manually built from the cleaned data; it is not automatically generated by Python.
- The analysis does not include machine learning, deep learning, forecasting, or customer churn modeling.
- Better profitability analysis would need extra data such as product cost, shipping cost, returns, and marketing spend.
