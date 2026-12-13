# Electricity Billing & Smart Appliance Consumption System

A database mini-project that organizes customer information, electrical appliances, appliance usage, electricity-cost calculations, monthly bills, and energy-saving alternatives.

## Project contents

- `Mini_project _electricity.pdf` — original project report.
- `ERD.md` — proposed logical Entity Relationship Diagram and relationship notes.
- `DATABASE_NORMALIZATION.md` — explanation of 1NF, 2NF, and 3NF as applied to this project.

## Project overview

The project helps users and electrical-appliance stores understand electricity consumption, identify which appliances consume the most electricity, and explore suitable energy-efficient alternatives. It records appliance-level usage, calculates monthly energy consumption and estimated costs, and summarizes the results in customer bills.

## Data sections in the report

| Section | Purpose | Main attributes shown |
|---|---|---|
| Customer | Stores customer contact information | Customer ID, Customer Name, Phone, City |
| Electrical Appliance | Stores appliance details and rated power | Appliance ID, Appliance Name, Power (Watt), Category |
| Appliance Consumption | Shows usage for a customer over a billing period | Appliance, Power (W), Hours / Day, Days Used, Monthly Use (kWh) |
| Appliance Electricity Cost | Calculates the cost for each appliance | Appliance, Monthly Use (kWh), Rate (SAR / kWh), Monthly Cost (SAR) |
| Monthly Electricity Bill | Summarizes monthly charges for each customer | Bill ID, Customer ID, Billing Month, Consumption, Energy Cost, VAT, Total |
| Energy-Saving Alternatives | Lists more efficient alternatives | Original Appliance, Alternative, Example Power, Estimated Saving |

## Relationships & Cardinality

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

## Oracle SQL script

The runnable Oracle script is [`oracle_electricity_database.sql`](oracle_electricity_database.sql). It creates the tables, primary and foreign keys, a calculated cost view, sample records, and test queries. Open Oracle FreeSQL, create or open a SQL Worksheet, paste the script, and run it. The script targets Oracle Database 12c or later because it uses identity columns and virtual columns.

## ER diagram

See [ERD.md](ERD.md) for the proposed logical ER diagram and detailed relationship/cardinality notes.

## Database normalization

See [DATABASE_NORMALIZATION.md](DATABASE_NORMALIZATION.md) for the project's 1NF, 2NF, and 3NF review, including the design point concerning `power_watt` in the appliance-consumption table.

**Design note:** The PDF presents example tables and sample data rather than a complete SQL schema. The ERD therefore makes the logical links explicit: appliance-usage records connect a customer to an appliance, and monthly bills belong to a customer. These links should be confirmed against the final database implementation if a formal schema is required.
