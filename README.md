# Promotional Effectiveness & Profitability Analysis

### A SQL and Power BI business intelligence portfolio project

**Tools:** PostgreSQL, pgAdmin, Microsoft Power BI, DAX\
**Dataset:** Dominick's Finer Foods scanner data, Kilts Center for Marketing, University of Chicago Booth School of Business\
**Period:** September 1989 to May 1997\
**Categories:** Canned Seafood, Soft Drinks and Laundry Detergents\
**Currency:** USD

[![Watch the 71-second video](images/video-poster.jpg)](video/promotional-effectiveness-video.mp4)

*Select the picture for a 71-second video of the main findings.*

| Folder | What is inside |
|---|---|
| [`sql/analysis/`](sql/analysis) | Raw tables, the eight reporting views, and data checks |
| [`sql/normal-week-comparison/`](sql/normal-week-comparison) | Compares each promotion with a normal week, and builds the report tables |
| [`images/`](images) | Pictures of the report pages |
| [`video/`](video) | The video and its captions |

![Executive Overview page](images/1-executive-overview.jpg)

## Project overview

Promotions are a major part of retail pricing, but higher sales do not always mean higher profit. This project uses historical data from Dominick's Finer Foods, a Chicago supermarket chain, to examine promotional performance, product profitability and store results across three product categories.

PostgreSQL prepares, calculates and checks the data. Power BI presents it as a six-page report for management. The analysis supports business discussion. It does not prove that promotions caused the differences.

## Business problem

A promotion can bring in a lot of revenue and keep very little profit. Judging promotions on sales alone gives an incomplete picture. This project asks:

1. How do promotion types compare on sales, revenue, gross profit and margin?
2. Which categories and products contribute most to recorded gross profit?
3. Which products have negative or weak recorded profitability?
4. How does profitability vary across stores and over time?
5. What data quality issues and limits should management consider before deciding?

## Key findings

- **Promotions sell.** Promoted items sold 3.4 times a normal week and brought in $220.4M of extra revenue. They made up 51.1% of all sales.
- **Recorded promotion profit collapsed in mid-1992.** Promotions earned $19.8M more than normal weeks before 16 July 1992, and $20.4M less after it.
- **Deeper price cuts were not the cause.** Soft drinks price cuts were 33% before and 29% after. What changed was recorded cost: it used to fall 46% during a promotion, and then fell only 9%. Across all three categories, price cuts were 30% before and 28% after, and recorded cost fell 39% and then 8%.
- **24-can packs carry most of the loss.** They earned $12.7M less than normal weeks after July 1992, out of $20.7M for all soft drinks.

![Promotion Effectiveness page](images/2-promotion-effectiveness.jpg)

### 1. Overall financial performance

| Metric | Result |
|---|---:|
| Total revenue | $682.80M |
| Total gross profit | $79.87M |
| Gross profit margin | 11.70% |
| Products | 2,466 |
| Stores | 93 |

### 2. Promotion performance

| Promotion type | Records | Revenue | Gross profit | Margin | Margin before 16 Jul 1992 | Margin after |
|---|---:|---:|---:|---:|---:|---:|
| Bonus buy (`B`) | 2,459,178 | $161.69M | $17.88M | 11.06% | 27.4% | 1.7% |
| Price reduction (`S`) | 1,750,260 | $183.02M | $1.57M | 0.86% | 36.4% | -6.6% |
| Coupon (`C`) | 39,268 | $4.18M | $1.05M | 25.18% | 26.4% | 1.5% |
| Uncoded | 12,078,554 | $328.35M | $60.00M | 18.27% | 21.7% | 15.9% |
| Other codes (`G`, `L`, `M`) | 74,270 | $5.57M | -$0.63M | -11.27% | none | -11.3% |

Over the full period, bonus buys look far more profitable than price reductions. The split shows why that is misleading. Price reductions had the higher margin before July 1992, and 83% of their revenue came after it, when recorded margins were much lower.

Coupons look strongest overall, but 95% of their revenue came before the change.

### 3. Product profitability

- The **top 10 products** by gross profit were all soft drinks. Together they earned $12.63M, or 15.8% of the total. Of that, $10.89M came before July 1992.
- The **bottom 10 products** recorded -$10.91M together. Nine were soft drinks and one was a laundry detergent. Seven were 24-can packs. As a group, they lost money only after July 1992. In total, 164 of the 2,466 products had negative gross profit over the full period.

![Product Profitability page](images/3-product-profitability.jpg)

### 4. Store performance

Store margins run from -0.7% to 17.7%. Some stores opened after July 1992, when recorded margins were lower, so stores should be compared within one period.

![Stores and Trends page](images/4-stores-and-trends.jpg)

## Management priorities and recommended actions

| Management finding | Supporting evidence | Business implication | Recommended action | Priority |
|---|---|---|---|---|
| **1. Price reductions warrant an immediate profitability review** | Price reductions kept a 0.86% margin and bonus buys 11.06%. After 16 July 1992, price reductions earned $15.8M less than normal weeks, $9.1M of it on 24-can packs | The 10.20 point gap mixes two periods. Before the change, price reductions led with 36.4% against 27.4%. The fall follows recorded soft drinks cost, not deeper discounts | Confirm whether supplier support still reaches recorded cost. Then review discount depth, selling prices and acquisition costs, starting with 24-can packs | High |
| **2. Soft drinks products are an important source of gross profit** | The top 10 products are all soft drinks. They earned $12.63M, or 15.8% of gross profit. $10.89M of it came before July 1992 | Profit is concentrated in a small group of products. Disruption to them could affect the whole category | Review their margin sustainability, sales, distribution and availability. Prioritize protecting their existing contribution | Medium |
| **3. Products with negative gross profit need targeted investigation** | The bottom 10 products recorded -$10.91M: nine soft drinks and one laundry detergent. Seven are 24-can packs | As a group they lost money only after July 1992, so the cost record needs checking before the products are judged | Investigate pricing, acquisition costs, promotions and sales patterns by product before changing prices or assortment | High |
| **4. Coupon profitability needs validation before expansion** | Coupons kept a 25.18% margin on 39,268 records, against 2.46M bonus buy records. 95% of coupon revenue came before July 1992 | The higher margin does not show that coupons work better. Product, store and period mix may explain it | Run a controlled, like-for-like comparison across products, categories and stores before investing more | Medium |

These are priorities for investigation. They are not guaranteed profit improvements.

![Management Decisions page](images/5-management-decisions.jpg)

## The Power BI report

| Page | What it shows |
|---|---|
| Executive Overview | Promotion profit against a normal week, margin over time, and results by category |
| Promotion Effectiveness | Bonus buys against price reductions before and after July 1992, and price against recorded cost |
| Product Profitability | Top 10 and bottom 10 products, the largest promotion shortfalls, revenue against margin, and product details |
| Stores & Trends | Store results, a store by category margin table, and trends over time |
| Management Decisions | Four priorities with evidence, implications and actions |
| Data Confidence | Data checks, limits and the management interpretation |

The first four pages can be filtered by category and period. Stores & Trends can also be filtered by promotion type and store.

## Data preparation and method

### Filters

A record is kept when `ok` is 1, price and quantity are above zero, and units sold are not negative. In this data, no record that passes has zero units sold. UPC `179` in the soft drinks file is a blood glucose screening, not a drink, so it is left out.

### Calculations

- **Revenue:** `price * move / qty`, because the price is for a bundle of `qty` items
- **Gross profit:** `revenue * profit / 100`, because `profit` is a margin percentage
- **Gross profit margin:** total gross profit divided by total revenue, not an average of record margins

### Comparing a promotion with a normal week

A **normal week** is the average of regular-price weeks for the same product in the same store, within eight weeks before or after. At least four such weeks are needed. Regular price means at least 95% of the highest uncoded price nearby, which keeps out price cuts that nobody coded.

- **Sales lift:** units on promotion divided by units in a normal week
- **Extra profit:** recorded profit on promotion minus profit in a normal week

In the half-year charts, the first two weeks of July 1992 count with the first half, so every point falls on one side of the change.

81% of promoted records had enough normal weeks to compare. Lift and extra profit use those records. Revenue and margin use every record.

### Promotion codes

`B`, `S` and `C` are documented. `G`, `L` and `M` are not explained in the data manual, so they are reported separately and given no assumed meaning. A blank code is kept as uncoded, because it does not prove there was no promotion.

### SQL scripts

**`sql/analysis/`** builds the reporting views and checks them.

| Script | What it does |
|---|---|
| `01_raw_tables.sql` | Creates the six raw tables, with every column as text |
| `02_category_financials.sql` | Applies the filters and calculates revenue and gross profit: `v_tuna_financials`, `v_sdr_financials`, `v_lnd_financials` |
| `03_sales_reporting.sql` | Combines the categories and adds product names: `v_all_financials`, `v_sales_reporting` |
| `04_product_profitability.sql` | Summarises each product by promotion type: `v_product_profitability`, `v_product_profitability_pbi` |
| `05_store_weekly.sql` | Summarises each store and week: `v_store_weekly_pbi` |
| `06_validation.sql` | Checks that every view agrees with the one before it |
| `07_repeated_weeks_soft_drinks.sql` | Investigates the repeated weeks in soft drinks |
| `08_repeated_weeks_seafood_laundry.sql` | Runs the same checks on canned seafood and laundry detergents |

**`sql/normal-week-comparison/`** uses the same raw tables to compare promotions with normal weeks.

| Script | What it does |
|---|---|
| `01_clean_sales.sql` | Builds one clean sales table with the same filters |
| `02_promotion_lift.sql` | Finds the normal week for every record with window functions |
| `03_report_tables.sql` | Builds the star schema for Power BI |
| `04_checks.sql` | Checks totals, repeated weeks, cost changes and stocking up |
| `05_export.sql` | Exports the report tables |

## Data quality checks

| Check | Result |
|---|---|
| Records, revenue and gross profit | 16,401,530 records, $682,802,370.93 and $79,872,371.53. The reporting views, clean table and report tables agree to within a cent |
| Products | 278 canned seafood, 581 laundry detergents and 1,607 soft drinks, 2,466 in total |
| Weeks | 398 weeks with data, numbered 1 to 399. Week 219 has none |
| Calendar | The Dominick's data manual gives the dates. Week 1 starts on 14 September 1989 |
| Repeated weeks | Weeks 232 and 233 hold the same sales as weeks 230 and 231, apart from five records. The original download has the same repeat, so it is not an import error. They are kept, and make up 0.5% of revenue |
| Other ways to set the normal week | Using four weeks either side, or counting weeks with no sales, changes the main lifts only slightly |
| Stocking up | Sales in the week after a promotion were 94% to 105% of normal, so there is little sign of it |

## Analytical considerations, assumptions and limitations

| Area | Analytical consideration | Implication for management decisions |
|---|---|---|
| Promotion classification | Bonus buy, price reduction and coupon are documented. Codes `G`, `L` and `M` are not fully defined in the available documentation | Treat comparisons with undocumented codes as exploratory. Verify their meaning before making decisions based on them |
| Uncoded transactions | Transactions with a blank code cannot be conclusively identified as non-promotional | Do not use them as a verified non-promotional baseline |
| Acquisition cost | Gross profit relies on average acquisition cost, which may lag replacement cost. Supplier payments are not in the data | Margins may not reflect current product costs. Validate cost before pricing, assortment or campaign decisions |
| Causal interpretation | The analysis is observational. It does not isolate the effect of promotions from product, store and transaction mix | Differences are not proof that a promotion caused higher or lower profit. That needs a controlled evaluation |
| Historical time periods | Dates come from the week calendar in the data manual. Some weeks have no usable data | Trends can be read by date. Seasonal effects were not tested |
| Product classification | UPC 179 is a blood glucose screen, not a beverage, and was excluded from soft drinks | Category results reflect the corrected scope. Validate classifications before comparing categories |

### Management interpretation

The findings provide a historical assessment of recorded sales, gross profit, and promotional performance across the selected product categories. They are intended to identify areas for management review and further investigation, rather than establish causal promotional effects or guarantee future financial outcomes.

Decisions involving promotional investment, pricing adjustments, and product assortment should be supported by further validation of transaction classifications, acquisition costs, and comparable product-level performance.

## Skills demonstrated

- **SQL:** data cleaning, common table expressions, window functions, conditional aggregation, reconciliation
- **Power BI:** star schema, DAX measures, interactive filters, executive reporting
- **Analysis:** promotion lift, margin analysis, data quality investigation, management recommendations

## Data source and attribution

Dominick's Finer Foods data, James M. Kilts Center for Marketing, University of Chicago Booth School of Business. The Kilts Center provides it for academic research purposes only. For that reason, the raw files, the summary tables and the Power BI file are not included here. The pictures and video show the full report. The raw data can be downloaded from the [Kilts Center](https://www.chicagobooth.edu/research/kilts/research-data/dominicks).
