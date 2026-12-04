# Welkart NG: E-commerce Sales Performance Analysis

A four-page Power BI dashboard (backed by SQL analysis) that answers six business questions about Welkart NG, a Nigerian health and wellness e-commerce business, using orders from **January 2025 to September 2026**.

![Executive Overview](images/overview.png)
--- 
## Project Overview

Welkart NG is a Nigerian health and wellness e-commerce business
offering products across categories such as Supplements & Vitamins,
Fitness & Nutrition, Personal Care, Baby Care, Medical Devices, and
Sexual & Reproductive Health.

Despite experiencing consistent growth in orders and revenue, the
business raised concerns about declining profitability and increasing
fulfilment challenges.

The central question guiding this project was:

**Why is the business growing, but not making money at the same pace?**

I approached this as a business performance analysis, using MySQL to
clean, transform and analyse the data, and Power BI to develop an
interactive dashboard that translates the findings into actionable
business insights.

The analysis covers six key areas: sales growth, profitability,
discounting, customer performance, fulfilment, and business
recommendations.
---
## Business Objectives
The project aimed to answer the following questions:

1.  **Sales Growth:** How have revenue, order volume and Average Order
    Value (AOV) changed over time? Which product categories and states
    contribute most to growth?
2.  **Profitability:** How profitable is the business, and how does
    profit margin vary over time and across product categories?
3.  **Discounting:** How do different discount levels relate to profit
    margins, returns and cancellations?
4.  **Customer Performance:** Which acquisition channels attract
    customers who make repeat purchases? Is the channel bringing in the
    most customers also delivering the most value?
5.  **Fulfilment:** How do delivery times, cancellations, failed
    deliveries and returns vary by state, payment method and time?
6.  **Recommendations:** What actions can the business take to improve
    profitability, customer retention and operational efficiency?
---
## Dataset Overview

The analysis uses simulated e-commerce transaction data covering January
2025 to September 2026.

The project brief describes four datasets:

  -----------------------------------------------------------------------
  Dataset                             Description
  ----------------------------------- -----------------------------------
  Customers                           Customer information, including
                                      signup date, state and acquisition
                                      channel

  Products                            Product details, categories, unit
                                      costs and list prices

  Orders                              Order dates, delivery locations,
                                      payment methods, order status,
                                      discounts and delivery time

  Order Items                         Product-level details, including
                                      quantities and unit prices
  -----------------------------------------------------------------------

### Dataset Summary

  Metric                     Value
  -------------------- -----------
  Reporting Period       21 months
  Total Customers            9,000
  Buyers                     8,310
  Total Orders              20,308
  Delivered Orders          17,498
  Units Sold                42,753
  Product Categories             6
  States Represented            15

*Note: The dataset is simulated and intended for analytical and
portfolio purposes.*
---
## Tools and Technologies

-   **MySQL:** Data validation, cleaning, transformation, relational
    joins, CTEs, aggregate functions, subqueries and window functions.
-   **Power BI:** Data modelling, DAX measures, interactive
    visualisations and dashboard development.
---
## Data Preparation and SQL Analysis

I used MySQL to prepare the datasets for analysis and investigate the
business questions.
---
### Data Cleaning

The preparation process involved:

-   Inspecting table structures, row counts and distinct records.
-   Checking for duplicate records and duplicate identifiers.
-   Standardising inconsistent text values across categories, states,
    payment methods and order statuses.
-   Handling blank acquisition-channel values.
-   Converting columns to appropriate data types, including dates,
    numeric values and identifiers.
-   Investigating missing delivery-day values and distinguishing
    cancelled orders from records with missing delivery information.
-   Checking for invalid quantities, prices and costs.
-   Validating relationships between customers, orders, products and
    order items.
---
### SQL Techniques Applied

-   Data Definition Language (DDL) and Data Manipulation Language (DML)
-   Data type conversion and conditional updates
-   Aggregate functions and GROUP BY
-   Joins across relational tables
-   Common Table Expressions (CTEs)
-   CASE statements
-   Subqueries
-   Window functions, including LAG() and ROW_NUMBER()
-   Date functions and time-based analysis
---
### Analytical Approach

The SQL analysis focused on:

-   Monthly and quarterly sales trends.
-   Year-over-year revenue growth.
-   Revenue and growth contribution by product category and state.
-   Profit and profit margin analysis.
-   Discount-band performance.
-   Repeat purchase behaviour by acquisition channel.
-   Delivery performance across states, payment methods and time
    periods.
-----
## Key Findings and Business Insights

### 1. Sales Growth: Revenue Is Growing, but Order Value Is Not
![Overview](Dashboards/Overview.png)

-   Net sales reached **₦307.29 million** across the reporting period.
-   The business recorded **20,308 orders** and sold **42,753 units**.
-   Year-over-year sales growth was **177.17%**, comparing
    January--September 2026 with the same period in 2025.
-   Delivered order volume increased consistently across quarters.
-   Average Order Value remained broadly stable between ₦17,000 and
    ₦19,000 before falling to approximately ₦16,500 in Q3 2026.
-   Lagos, FCT and Rivers were among the leading contributors to sales
    growth.
-   Fitness & Nutrition and Supplements & Vitamins each contributed
    approximately 27% of revenue growth.

**Business Insight:** Growth is being driven primarily by increased
order volume rather than larger customer baskets. The decline in AOV
during Q3 2026 deserves attention.

### 2. Profitability: Strong Revenue Does Not Automatically Mean Stronger Margins
![Profitability](Dashboards/Profitability.png)

-   Total profit was **₦89.12 million**.
-   Overall profit margin stood at **29%**.
-   Average discount was **9%**.
-   Profit per order was approximately **₦5,093**.
-   Profit margins declined during Q2 and Q3 2026, alongside an increase
    in average discount levels.
-   Supplements & Vitamins recorded the highest category margin at
    **34.63%**.
-   Medical Devices recorded the lowest margin at **18.37%**, despite
    having the highest AOV of approximately ₦26,126.

**Business Insight:** Revenue growth needs to be evaluated alongside
margins. Medical Devices may require a review of its pricing and product
costs, while the decline in overall margins warrants closer monitoring.

### 3. Discounting: Deeper Discounts Come at a Significant Margin Cost

The analysis revealed a clear relationship between discount levels and
profitability.

  Discount Band     Profit Margin   Return Rate
  --------------- --------------- -------------
  0%                       34.91%         3.04%
  1--10%                   29.11%         3.07%
  11--20%                  23.50%         2.85%
  21--30%                  12.62%         5.07%
  30%+                      2.72%         4.77%

-   Profit margin declined from **34.91%** on orders without discounts
    to just **2.72%** on orders receiving discounts above 30%.
-   Return rates increased at deeper discount levels.
-   Cancellation rates remained relatively stable across discount bands.

**Business Insight:** Deep discounting significantly reduces the margin
retained on sales. Discounts above 20% deserve closer scrutiny,
particularly where they are not accompanied by measurable improvements
in customer retention or other business outcomes.

### 4. Customer Performance: The Biggest Acquisition Channel Is Not the Most Valuable
![Customers](Dashboards/Customers.png)
-   The business had **9,000 customers**, of whom **8,310** made
    purchases.
-   **4,239 customers** made repeat purchases.
-   The overall repeat purchase rate was **51.01%**.
-   Net sales per buyer averaged approximately **₦36,980**.

Channel performance revealed an important difference between customer
acquisition volume and customer value:

-   **Referral:** Highest repeat purchase rate at approximately 69.94%,
    with net sales per buyer of about ₦51K.
-   **Email/WhatsApp:** Repeat purchase rate of 67.58%, with net sales
    per buyer of about ₦44K.
-   **Social Media Ads:** Largest acquisition channel, bringing in 3,321
    customers, but had the lowest repeat purchase rate at 31.94% and net
    sales per buyer of approximately ₦26K.

**Business Insight:** Acquiring more customers does not necessarily
translate into greater customer value. Referral and Email/WhatsApp
customers demonstrate stronger repeat-purchase behaviour than customers
acquired through Social Media Ads.

### 5. Fulfilment: Delivery Challenges Are Affecting Operational Performance
![Fulfillment](Dashboards/Fulfillment.png)
-   Average delivery time was **3.10 days**.
-   Overall delivery rate was **86.16%**.
-   Cancellation rate was **6.02%**.
-   Failed delivery rate was **4.39%**.
-   Return rate was **3.43%**.

Further analysis revealed:

-   Pay on Delivery had the highest cancellation rate at **12.12%**,
    compared with approximately 2.63%--3.27% for other payment methods.
-   Kaduna, Kano, Sokoto, Borno and Plateau recorded some of the highest
    failed delivery rates, at approximately 9%--12%.
-   Delivery in these states took approximately 6--7 days, compared with
    the overall average of 3.10 days.
-   Failed delivery rates increased during Q2 2026 and remained elevated
    in Q3 2026.
-   Return rates also increased, reaching approximately 4% in Q3 2026.

**Business Insight:** Fulfilment challenges are not evenly distributed
across the business. Payment method and delivery location are important
areas for operational improvement.
---
## Business Recommendations

Based on the findings, I identified the following priority actions:

1.  **Review the discount strategy:** Set tighter controls on discounts
    above 20% and evaluate promotions based on their contribution to
    profit, not revenue alone.
2.  **Invest in higher-value acquisition channels:** Strengthen referral
    and Email/WhatsApp acquisition strategies, which demonstrate
    stronger repeat purchase rates and net sales per buyer.
3.  **Improve Social Media Ads customer retention:** Introduce
    post-purchase email and WhatsApp engagement to encourage first-time
    buyers to return.
4.  **Reduce Pay on Delivery cancellations:** Improve order confirmation
    processes and consider incentives for prepaid payment methods.
5.  **Improve last-mile delivery performance:** Investigate courier
    performance, address verification and delivery processes in states
    with high failed delivery rates.
6.  **Review Medical Devices profitability:** Investigate product costs
    and pricing to understand why the category has the highest AOV but
    the lowest profit margin.
---
## Power BI Dashboard

The analysis was translated into a four-page interactive Power BI
dashboard.

### Dashboard Pages

1.  **Executive Overview:** Overall business performance, sales trends,
    revenue growth, orders, AOV and category/state contributions.
2.  **Profitability:** Profit, profit margins, category performance and
    the relationship between discount levels and profitability.
3.  **Customers Performance:** Customer acquisition channels, repeat
    purchase rates, customer value and top customers.
4.  **Fulfilment:** Delivery performance, cancellations, failed
    deliveries and returns across states, payment methods and time.

## Limitations and Further Analysis

-   **Campaign analysis:** A direct comparison of revenue and profit
    margins during campaign and non-campaign periods was not completed
    because the analysis did not include a campaign indicator.
-   **Correlation versus causation:** The relationship between higher
    discounts and lower profit margins is an observed pattern. Further
    testing would be required to establish causation.
-   **Reporting period:** September 2026 is the final month available.
    Year-over-year growth was therefore calculated using
    January--September for both years.
-   **Further analysis:** Customer cohort retention by acquisition
    channel and a Q4 2026 sales forecast would provide additional
    insight.

## Conclusion

The analysis shows that Welkart NG has achieved significant revenue
growth, but growth alone does not provide a complete picture of business
performance.

The findings highlight three important areas requiring attention: the
impact of deeper discounts on profitability, the difference in customer
value across acquisition channels, and fulfilment challenges affecting
specific locations and payment methods.

The key takeaway is that **sustainable growth requires more than
acquiring customers and increasing order volume. It also requires
protecting profit margins, retaining valuable customers and delivering
orders efficiently.**

This project demonstrates how SQL and Power BI can be used together to
move from raw transactional data to business insights that support
better decision-making.

------------------------------------------------------------------------

**Author:** Ese Rejoice Adaeze\
**Tools:** MySQL \| Power BI\
**Project:** Welkart NG E-commerce Sales Performance Analysis
