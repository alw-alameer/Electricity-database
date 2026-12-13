# Database Normalization

## Purpose

Database normalization organizes data into related tables to reduce unnecessary duplication, improve consistency, and make updates easier. This document reviews the six data sections presented in the Electricity Billing & Smart Appliance Consumption System report and compares them with the current Oracle SQL implementation.

## Project structure

The project report presents six data sections:

1. Customer
2. Electrical Appliance
3. Appliance Consumption
4. Appliance Electricity Cost
5. Monthly Electricity Bill
6. Energy-Saving Alternatives

In the current Oracle script, five sections are implemented as physical tables. **Appliance Electricity Cost** is implemented as the calculated view `APPLIANCE_ELECTRICITY_COST_V`.

## 1. First Normal Form (1NF)

**Rule:** Each field should contain a single, atomic value, and each row should be identifiable.

**Application to this project:**

- Customer details are stored in separate columns such as `customer_name`, `phone`, and `city`.
- Appliance details such as `appliance_name`, `power_watt`, and `category` are stored in individual columns.
- Each appliance-consumption record stores one customer reference, one appliance reference, and its usage details.
- Energy-saving alternatives are stored as separate records rather than as a list inside one field.

The current table definitions use individual scalar columns and primary keys, which supports the 1NF structure.

## 2. Second Normal Form (2NF)

**Rule:** A table must first satisfy 1NF, and every non-key attribute must depend on the whole candidate key, not just part of a composite key.

**Application to this project:**

- The current physical tables use single-column primary keys such as `customer_id`, `appliance_id`, `consumption_id`, `bill_id`, and `alternative_id`.
- Because each primary key consists of one column, there cannot be a partial dependency on only part of that primary key.
- The monthly bill table also has a unique constraint on `(customer_id, billing_month)`, ensuring one bill per customer for a billing month in this implementation.

This supports 2NF for the current primary-key design, provided the attributes are correctly dependent on their row's key.

## 3. Third Normal Form (3NF)

**Rule:** A table must satisfy 2NF, and non-key attributes should depend on the key, the whole key, and nothing but the key. Non-key attributes should not depend on other non-key attributes.

**Application to this project:**

- Customer information is kept in `CUSTOMERS`, rather than being repeated in appliance or bill records.
- Appliance descriptions are kept in `ELECTRICAL_APPLIANCES`.
- `APPLIANCE_CONSUMPTION` refers to customers and appliances through foreign keys.
- Energy-saving alternatives are stored separately and linked to their original appliance.
- Appliance electricity cost is calculated in a view, avoiding the need to store a repeated calculated cost in another physical table.

### Design point to confirm: appliance power

The current SQL script contains `power_watt` in both `ELECTRICAL_APPLIANCES` and `APPLIANCE_CONSUMPTION`.

- If the consumption value is intended to be the appliance's current rated power, storing it in both places duplicates data. In that case, it is better to keep the rated power in `ELECTRICAL_APPLIANCES` and retrieve it through a join.
- If the consumption value is a snapshot of the power used for that specific record (for example, to preserve historical information when an appliance's rated power changes), keeping it in `APPLIANCE_CONSUMPTION` can be intentional. The project documentation should state that meaning clearly.

For this reason, the current design should be described as **structured to support 3NF, subject to confirming the purpose of the duplicated `power_watt` attribute**. This document does not change the SQL schema.

## Normalization summary

| Normal Form | Main requirement | Application in this project |
|---|---|---|
| 1NF | Atomic values and identifiable rows | Separate columns and primary keys |
| 2NF | No partial dependency on a composite key | Current primary keys are single-column |
| 3NF | No transitive dependency between non-key attributes | Customer, appliance, usage, and alternative details are separated; confirm the meaning of `power_watt` in consumption |

## Benefits to the project

- Reduces unnecessary repetition of customer and appliance information.
- Helps maintain consistent customer and appliance details.
- Uses primary and foreign keys to connect related records.
- Calculates appliance cost through a view instead of storing a repeated derived value.
- Makes the database easier to maintain and extend.

## Scope note

The project report presents sample data sections rather than a complete formal relational schema. This normalization review is based on the current `oracle_electricity_database.sql` implementation and the six sections listed in the report. It is a design explanation, not a claim that the database has undergone an automated normalization audit.
