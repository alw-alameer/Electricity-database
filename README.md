# Electricity Billing & Smart Appliance Consumption System


A database mini-project that organizes customer information, electrical appliances, appliance usage, electricity-cost calculations, monthly bills, and energy-saving alternatives.

## 1. Project contents

1. `Mini_project _electricity.pdf` — original project report.
2. `oracle_electricity_database.sql` — Oracle SQL script for creating the database objects and sample data.
3. `ERD.md` — proposed logical Entity Relationship Diagram and relationship notes.
4. `DATABASE_NORMALIZATION.md` — explanation of 1NF, 2NF, and 3NF as applied to this project.
5. `ELECTRICITY_CONSUMPTION_ANALYZER.sql` — user-facing Oracle reports for monthly appliance consumption, estimated costs, bill-increase investigation, and energy-saving alternatives.

## Database Development Lifecycle

### 1. Database Planning

### 2. Requirements Collection and Analysis

### 3. Conceptual Database Design

### 4. Logical Database Design

### 5. Physical Database Design

### 6. Database Implementation

### 7. Data Insertion

### 8. Database Testing

## 2. Project overview

The project helps users and electrical-appliance stores understand electricity consumption, identify which appliances consume the most electricity, and explore suitable energy-efficient alternatives. It records appliance-level usage, calculates monthly energy consumption and estimated costs, and summarizes the results in customer bills.


## 3. Use Case Overview

This section describes how customers and electrical-appliance stores can use the database and its information.

#### System Actors

| Actor | Description |
|---|---|
| Customer / User | Monitors electricity consumption, reviews monthly bills, and identifies appliances with high electricity usage. |
| Electrical Appliance Store | Uses appliance information and consumption comparisons to help customers explore energy-efficient alternatives. |

#### Main Use Cases

| # | Use Case | Description |
|---|---|---|
| 1 | View Appliance Information | View electrical appliance details and power ratings. |
| 2 | Record Appliance Usage | Record appliance operating hours and usage days. |
| 3 | Calculate Electricity Consumption | Calculate monthly electricity consumption in kWh. |
| 4 | Calculate Electricity Cost | Estimate the electricity cost associated with each appliance's consumption. |
| 5 | View Monthly Electricity Bill | Review monthly consumption and billing details. |
| 6 | Identify High-Consumption Appliances | Identify appliances with the highest recorded electricity consumption. |
| 7 | Investigate Electricity Bill Increases | Compare appliance consumption across months to identify which appliances contributed most to an increase in estimated electricity costs. |
| 8 | Explore Energy-Saving Alternatives | Find more energy-efficient alternatives that may help reduce electricity consumption. |

#### Electricity Bill Increase Investigation

When a customer notices an unexpected increase in an electricity bill, the database can help investigate the increase by:

1. Comparing each appliance's recorded consumption in the current month with previous months.
2. Identifying appliances whose recorded consumption has increased.
3. Calculating the estimated cost associated with each appliance's consumption.
4. Highlighting the appliances that contributed most to the increase in recorded consumption and estimated costs.
5. Showing energy-saving alternatives that may help reduce future electricity costs.

This feature requires appliance-consumption records for multiple months. It identifies the largest contributors based on the recorded data; it does not independently prove the cause of a bill increase.

#### Expected Benefits

- Help users understand their electricity consumption.
- Identify appliances with high or increasing electricity usage.
- Support investigation of unexpected increases in electricity bills.
- Help appliance stores recommend energy-efficient alternatives.
- Encourage informed energy-saving decisions.

## 4. Data sections in the report

| Section | Purpose | Main attributes shown |
|---|---|---|
| Customer | Stores customer contact information | Customer ID, Customer Name, Phone, City |
| Electrical Appliance | Stores appliance details and rated power | Appliance ID, Appliance Name, Power (Watt), Category |
| Appliance Consumption | Shows usage for a customer over a billing period | Appliance, Power (W), Hours / Day, Days Used, Monthly Use (kWh) |
| Appliance Electricity Cost | Calculates the cost for each appliance | Appliance, Monthly Use (kWh), Rate (SAR / kWh), Monthly Cost (SAR) |
| Monthly Electricity Bill | Summarizes monthly charges for each customer | Bill ID, Customer ID, Billing Month, Consumption, Energy Cost, VAT, Total |
| Energy-Saving Alternatives | Lists more efficient alternatives | Original Appliance, Alternative, Example Power, Estimated Saving |

## 5. Relationships & Cardinality

The six sections in the project report are connected through the following relationships. The cardinality describes how many records in one section can be associated with records in another section.

| # | First table / entity | Relationship | Second table / entity | Cardinality |
|---|---|---|---|---|
| 1 | Customer | Records | Appliance Consumption | 1 : N |
| 2 | Electrical Appliance | Is used in | Appliance Consumption | 1 : N |
| 3 | Customer | Receives | Monthly Electricity Bill | 1 : N |
| 4 | Electrical Appliance | Has alternatives | Energy-Saving Alternatives | 1 : N |
| 5 | Appliance Consumption | Produces a calculated cost in | Appliance Electricity Cost (VIEW) | 1 : 1 |

### Cardinality explanation

- **One-to-Many (1:N):** One customer or appliance can be associated with multiple related records. Each appliance-consumption record belongs to one customer and refers to one electrical appliance. Each monthly bill belongs to one customer. Each energy-saving alternative refers to one original appliance.
- **One-to-One (1:1):** Each appliance-consumption record produces one corresponding calculated cost row in the appliance electricity cost view.

**Implementation note:** The report presents six data sections. In the Oracle SQL script, five are physical tables created with `CREATE TABLE`, while **Appliance Electricity Cost** is implemented as the calculated view `APPLIANCE_ELECTRICITY_COST_V`, not as a separate physical table.

## Calculation formulas

**Monthly energy consumption**

`Monthly kWh = (Power in Watts × Hours per Day × Days Used) ÷ 1000`

**Monthly appliance cost**

`Monthly Cost = Monthly kWh × Rate per kWh`

The report uses an illustrative electricity rate of **0.18 SAR/kWh** and shows **15% VAT** in its sample bills. These are the values used in the project examples, not a statement of current utility tariffs.

## Sample result from the report

For Customer 1 in October 2026:

- Total consumption: **1,477.5 kWh**
- Energy cost: **265.95 SAR**
- VAT (15%): **39.89 SAR**
- Total bill: **305.84 SAR**

## 6. Oracle SQL script

The runnable Oracle script is [`oracle_electricity_database.sql`](oracle_electricity_database.sql). It creates the tables, primary and foreign keys, a calculated cost view, sample records, and test queries. Open Oracle FreeSQL, create or open a SQL Worksheet, paste the script, and run it. The script targets Oracle Database 12c or later because it uses identity columns and virtual columns.

## 7. ER diagram

See [ERD.md](ERD.md) for the proposed logical ER diagram and detailed relationship/cardinality notes.

## 8. Database normalization

See [DATABASE_NORMALIZATION.md](DATABASE_NORMALIZATION.md) for the project's 1NF, 2NF, and 3NF review, including the design point concerning `power_watt` in the appliance-consumption table.

**Design note:** The PDF presents example tables and sample data rather than a complete SQL schema. The ERD therefore makes the logical links explicit: appliance-usage records connect a customer to an appliance, and monthly bills belong to a customer. These links should be confirmed against the final database implementation if a formal schema is required.

## 9. Electricity Consumption Analyzer

The [`ELECTRICITY_CONSUMPTION_ANALYZER.sql`](ELECTRICITY_CONSUMPTION_ANALYZER.sql) file helps customers use the database to understand their own appliance electricity consumption.

It provides:
- A monthly report ranking appliances from highest to lowest consumption.
- Estimated appliance electricity costs, VAT, and total cost using the editable sample rates.
- A comparison between two months to identify appliances with increased recorded consumption and estimated cost.
- The best energy-saving alternative recorded for each appliance, with estimated energy and cost savings.

**How to use:**
1. Run [`oracle_electricity_database.sql`](oracle_electricity_database.sql) once to create the database objects and sample records. If the tables already exist in your schema, do not run the setup script again.
2. Open `ELECTRICITY_CONSUMPTION_ANALYZER.sql` in Oracle FreeSQL using the same schema.
3. Run the two lookup queries at the top to find your `customer_id` and the available `appliance_id` values.
4. Add your own appliance-usage records to `APPLIANCE_CONSUMPTION`. The file contains an INSERT template in comments; customize it with your customer ID, appliance ID, month, power, hours per day, and days used, then run the INSERT and COMMIT.
5. Enter your customer ID and report month in the PARAMETERS section of Report 1, then run that SELECT statement to see monthly consumption, estimated costs, and alternatives.
6. To investigate a bill increase, enter the customer ID and the previous and current months in Report 2. Add usage records for both months before running the comparison; the report compares only appliances with recorded data in both months and does not treat missing records as zero consumption.
7. Enter the customer ID and billing month in Report 3 to view a saved monthly bill, if one has been recorded.

**Important:** This is a SQL-based analysis tool, not a graphical application. Users interact with it through an Oracle SQL Worksheet. The analyzer reads the data already stored in the database; users must enter accurate appliance usage records for meaningful results. The sample electricity rate (0.18 SAR/kWh) and VAT (15%) are editable project-example values, not a statement of current utility tariffs. Estimated savings are based on the alternative percentages recorded in the database and are not guaranteed.

## Project Credits

**Project:** Electricity Billing & Smart Appliance Consumption System

**Prepared By:**

1. Alwaleed Alameer
2. Abdullah Qasadi
