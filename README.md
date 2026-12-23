# Late Delivery Root Cause and Cost Analysis

I analysed about 180,000 supply chain order items to find out why over half of them are delivered late, and how much money is at stake. The work covers SQL cleaning and analysis, an Excel summary for managers, and a Power BI dashboard.

## Business problem

More than half of the orders in this dataset are flagged late. Which shipping modes, regions and product categories drive the lateness, and how much profit is lost on late and discounted orders?

## Dataset

[DataCo Smart Supply Chain for Big Data Analysis](https://www.kaggle.com/datasets/shashwatwork/dataco-smart-supply-chain-for-big-data-analysis) on Kaggle: 180,519 order items with shipping, region, category, discount and profit columns. The raw file is not in this repository because of its size. Download it from Kaggle and load it into SQL Server.

## Tools

Microsoft SQL Server (SSMS), Excel (pivot tables, charts), Power BI (DAX measures, slicers, dashboard).

## What I did

1. Loaded the CSV into SQL Server and checked it: row counts, duplicates, blanks, data types.
2. Found that each row is one order item (65,752 distinct orders), and that `Late_delivery_risk` matches the delivery status "Late delivery" exactly, so it is an actual late flag and not a risk score.
3. Removed 7,754 cancelled shipments (cancelled and suspected-fraud orders), leaving 172,765 order items.
4. Cleaned the data: removed extra spaces in region and category names, rounded money columns, and added a `days_late` column.
5. Analysed lateness by shipping mode, region, category, month and days late, then measured profit, discount and losses.
6. Built an Excel one-page summary and a two-page Power BI dashboard.

## Key findings

- **57.3% of items are late** (98,977 of 172,765).
- **Shipping mode is the driver.** First Class is 100% late, Second Class 79.8%, Same Day 47.9% and Standard Class 39.8%.
- **Promises are unrealistic.** First Class is promised in 1 day and always takes 2. Second Class is promised in 2 days and averages about 4.
- **Region and category barely matter.** Region late rates range from 51.6% to 60.2%, and the large categories all sit near 57%.
- **Lateness is mostly mild.** 58.6% of late items are only 1 day late. All 13,469 items that arrived 3 to 4 days late are Second Class.
- **Late items earn only $0.96 less profit each** ($21.62 against $22.58), at most about $95,000 in total. Discount rates are the same for late and on-time items (about 10.2%).
- **The bigger money problem is loss-making items.** About 32,295 items (18.7%) lose money, about $3.71 million in total, and the rate is the same whether delivery is late or not. Fishing has the largest loss (about $693K), and the top 8 categories hold about 85% of all losses.
- **Late rate is flat over time**, between 55% and 59% every month from 2015 to 2018.

## Recommendations

1. Reset the First Class promise to 2 days and the Second Class promise to 4 days. In my scenario the late rate falls from 57.3% to 41.9% after the first change and to 34.1% after both.
2. Look into Second Class operations, where deliveries really are 3 to 4 days late.
3. Review pricing and discount limits on high-value items in Fishing, Camping & Hiking and Cardio Equipment.

## Dashboard

![Overview page](dashboard/dashboard_overview.png)
![Details page](dashboard/dashboard_details.png)

## Limitations

- Resetting promises does not make delivery faster. The scenario only shows how much of the lateness comes from the promises themselves.
- The $0.96 profit gap is a comparison, not proof that lateness causes it.
- The data has no cost columns, so I cannot say why an item loses money.
- The patterns are very uniform (for example, First Class is exactly 100% late), so the data looks simulated. I treat this as a method demonstration.
- Monthly volume falls from about 5,000 to about 2,000 items from October 2017. The late rate does not change, and the data does not explain why.

## Project structure

```
late-delivery-analysis/
├── sql/          1_data_checks.sql, 2_data_cleaning_and_analysis.sql
├── excel/        late_delivery_summary.xlsx
├── dashboard/    late_delivery_dashboard.pbix, PDF and screenshots
├── reports/      late_delivery_one_pager.pdf
└── README.md
```

## How to reproduce

1. Download the dataset from Kaggle and import it into SQL Server as a table called `raw_orders`.
2. Run `1_data_checks.sql`, then `2_data_cleaning_and_analysis.sql`.
3. Open the Excel and Power BI files and refresh them against the `orders_clean` table.

## About me

Akshaya K V, data analyst. [LinkedIn](https://www.linkedin.com/in/akshaya-k-vishnudas)