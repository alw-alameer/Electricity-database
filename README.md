# Electricity Billing & Smart Appliance Consumption System


A database mini-project that organizes customer information, electrical appliances, appliance usage, electricity-cost calculations, monthly bills, and energy-saving alternatives.

## 1. Project contents

1. `Mini_project _electricity.pdf` — original project report.
2. `oracle_electricity_database.sql` — Oracle SQL script for creating the database objects and sample data.
3. `ERD.md` — proposed logical Entity Relationship Diagram and relationship notes.
4. `DATABASE_NORMALIZATION.md` — explanation of 1NF, 2NF, and 3NF as applied to this project.
5. `DATABASE_TESTING.sql` — read-only Oracle tests and a report of the top-consuming appliances with their best recorded energy-saving alternatives.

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

## 9. Database Testing Tool

The read-only testing script is [`DATABASE_TESTING.sql`](DATABASE_TESTING.sql). Run the main Oracle setup script first, then run the testing script in the same Oracle schema.

The tool checks the required tables and cost view, primary and foreign keys, referential integrity, consumption and cost calculations, VAT and bill totals, billing-month uniqueness, energy-saving alternative data, and business-rule constraints. It also produces a separate report showing the top three electricity-consuming appliances for each customer and month, together with the best recorded energy-saving alternative and estimated savings.

**How to use:**
1. Run [`oracle_electricity_database.sql`](oracle_electricity_database.sql) successfully in Oracle FreeSQL.
2. Open `DATABASE_TESTING.sql` in a SQL Worksheet connected to the same schema.
3. Run the complete script.
4. Review the first result set for PASS / FAIL results.
5. Review the second result set for the top-consuming appliances and their recommended alternatives.

The testing script uses SELECT statements only and does not change database records or objects. Estimated savings depend on the percentages stored for each alternative and the illustrative project rate of 0.18 SAR/kWh.

## Project Credits

**Project:** Electricity Billing & Smart Appliance Consumption System

**Prepared By:**

1. Alwaleed Alameer
2. Abdullah Qasadi
