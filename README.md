🚕 TezTaxi Operational & Driver Retention Analysis


📌 Project Overview

This end-to-end data analysis project investigates operational bottlenecks, supply-demand imbalances, and high driver churn within the TezTaxi ride-hailing platform. By combining SQL for data extraction and Python for statistical analysis and visualization, this study uncovers why drivers leave the platform and quantifies the financial impact of churn.

🛠 Tools & Technologies

• SQL: Data querying, filtering, aggregations, and cohort preparation.
• Python: Data manipulation, statistical testing, and visual storytelling using Pandas, SciPy (Spearman Correlation), and Matplotlib.

📊 Key Analysis & Quantified Findings


1. Hourly Supply vs. Demand Imbalance

• Analyzed 24-hour order volume, completed rides, and online driver availability.
• Peak Demand Bottlenecks: Identified severe supply shortages during morning (07:00–09:00, peaking at 4,200 orders vs. 1,180 drivers) and evening rush hours (17:00–19:00, peaking at 4,400 orders vs. 1,220 drivers), resulting in significant unfulfilled demand (~30% drop-off during peak hours).

2. Driver Retention & Churn Dynamics

• Tracked driver retention over a 24-week lifecycle, revealing a steep early drop-off: retention falls from 100% in Week 1 to 56% by Week 4, and stabilizes at 35.5% by Week 24.
• Early Activity Correlation: Found a strong positive Spearman correlation (r = +1.0) between trip volume in the first two weeks and 12-week retention:
	• Drivers completing 40+ trips achieved a 63% retention rate at Week 12.
	• Drivers completing <20 trips dropped to a 14% retention rate.

3. Bonus Structure & Financial Impact (CAC)

• Unrealistic Bonus Threshold: New drivers average 45 trips/week in their first week, falling far short of the 100+ trips/week bonus requirement (only 45% of the target), which reduces early motivation.
• Cost of Churn: With 2,400 drivers churning and being replaced monthly at a Customer Acquisition Cost (CAC) of 180,000 UZS per driver, the company spends 432 million UZS/month (5.184 billion UZS/year) solely to maintain its active driver base.

💡 Strategic Recommendations

1. Tiered Onboarding Bonuses: Replace the flat 100-trip bonus with a progressive, step-by-step milestone system (e.g., 40, 70, and 100 trips) for new drivers during their first month.
2. Peak-Hour Incentives: Introduce surge bonuses during 07:00–09:00 and 17:00–19:00 to boost online driver supply and capture lost orders.
3. A/B Testing: Run a randomized controlled experiment offering early-week incentives to new drivers to validate causal impact on 12-week retention.

📂 Repository Structure

• *.sql — SQL queries used for data extraction and metric aggregations.
• *.ipynb / *.py — Python scripts for retention modeling, statistical tests, and dual-axis visualizations.
• README.md — Executive summary, key metrics, and business recommendations.
