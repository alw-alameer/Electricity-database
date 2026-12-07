# Electricity Billing & Smart Appliance Consumption System

A database mini-project that organizes customer information, electrical appliances, appliance usage, electricity-cost calculations, monthly bills, and energy-saving alternatives.

## Project contents

- `Mini_project _electricity.pdf` — original project report.
- `ERD.md` — proposed logical Entity Relationship Diagram and relationship notes.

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

See [ERD.md](ERD.md) for the proposed logical ER diagram.

**Design note:** The PDF presents example tables and sample data rather than a complete SQL schema. The ERD therefore makes the logical links explicit: appliance-usage records connect a customer to an appliance, and monthly bills belong to a customer. These links should be confirmed against the final database implementation if a formal schema is required.

## Important notes

- The energy-saving power ratings and savings percentages in the report are illustrative estimates. Actual results depend on appliance model, energy label, size, settings, and usage.
- The PDF contains example customer names and phone numbers. Keep this repository private unless those details are fictional or have been removed.
