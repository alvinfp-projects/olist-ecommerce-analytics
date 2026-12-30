# E-commerce Sales & Delivery Analysis (Olist, Brazil)

End-to-end E-commerce Sales and Delivery analysis project using Python (Google Colab), PostgreSQL, and Tableau Public.

**Live Dashboard:** [View on Tableau Public](https://public.tableau.com/views/Olist_Ecommerce_Analytics_Project/OlistDashboard)

![Olist E-Commerce Dashboard](Olist%20E-Commerce%20Dashboard.png)

## Business Questions
1. How did monthly revenue trend from Jan 2017 to Aug 2018?
2. Which product categories drive the highest revenue?
3. How does late delivery relate to customer review scores?
4. Which states combine high revenue with high late delivery rates?

## Tools
Python (Google Colab: pandas) · PostgreSQL · Tableau Public

## Process
Data Cleaning (`Olist_Dataset_Cleaning_Python.ipynb`) → Relational Tables & Analytical View (`Olist_Dataset_Analysis_PostgreSQL.sql`) → Interactive Dashboard (Tableau Public)

## Key Insights & Recommendations
1. **Late delivery is linked to much lower reviews** (2.27 vs 4.29).
   → Flag at-risk orders early and proactively notify customers.
2. **RJ combines high revenue (R$1.75M) with a 12.14% late rate**, well above the 6.79% average.
   → Prioritize RJ for carrier performance and delivery estimate review.
3. **Revenue grew through 2017, then plateaued in 2018.**
   → Test retention and cross-sell campaigns, starting with the top categories (Health & Beauty, Watches & Gifts, Bed Bath & Table ≈ 26% of revenue).

## Limitations
- Brazilian data, delivered orders only, Jan 2017 – Aug 2018.
- Revenue excludes freight (`SUM(price)`).
- Late delivery vs. review score shows an association, not proof of causation.

## Data Source
[Olist Brazilian E-Commerce Public Dataset (Kaggle)](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)
