# Logical ER Diagram

This is a **proposed logical ERD** based on the six data sections shown in the project report. The PDF does not provide a formal SQL schema or explicitly list all foreign-key columns, so the relationships below make the implied links visible for database design.

```mermaid
erDiagram
    CUSTOMER ||--o{ APPLIANCE_CONSUMPTION : records
    ELECTRICAL_APPLIANCE ||--o{ APPLIANCE_CONSUMPTION : is_used_in
    CUSTOMER ||--o{ MONTHLY_ELECTRICITY_BILL : receives
    ELECTRICAL_APPLIANCE ||--o{ ENERGY_SAVING_ALTERNATIVE : has_alternative
    APPLIANCE_CONSUMPTION ||--|| APPLIANCE_ELECTRICITY_COST_VIEW : calculates

    CUSTOMER {
        int customer_id PK
        string customer_name
        string phone
        string city
    }

    ELECTRICAL_APPLIANCE {
        int appliance_id PK
        string appliance_name
        int power_watt
        string category
    }

    APPLIANCE_CONSUMPTION {
        int consumption_id PK
        int customer_id FK
        int appliance_id FK
        decimal power_watt
        decimal hours_per_day
        int days_used
        decimal monthly_use_kwh
    }

    MONTHLY_ELECTRICITY_BILL {
        int bill_id PK
        int customer_id FK
        string billing_month
        decimal consumption_kwh
        decimal energy_cost_sar
        decimal vat_sar
        decimal total_sar
    }

    ENERGY_SAVING_ALTERNATIVE {
        int alternative_id PK
        int appliance_id FK
        string alternative_name
        string example_power
        string estimated_saving
    }

    APPLIANCE_ELECTRICITY_COST_VIEW {
        int consumption_id
        decimal monthly_use_kwh
        decimal rate_sar_per_kwh
        decimal monthly_cost_sar
    }
```

**Diagram note:** `APPLIANCE_ELECTRICITY_COST_VIEW` is a derived view, not a physical database table. It is included to represent the sixth data section in the report.

## Relationships & Cardinality

| # | First table / entity | Relationship | Second table / entity | Cardinality | Implementation |
|---|---|---|---|---|---|
| 1 | Customer | Records | Appliance Consumption | 1 : N | Foreign key: `customer_id` in `APPLIANCE_CONSUMPTION` |
| 2 | Electrical Appliance | Is used in | Appliance Consumption | 1 : N | Foreign key: `appliance_id` in `APPLIANCE_CONSUMPTION` |
| 3 | Customer | Receives | Monthly Electricity Bill | 1 : N | Foreign key: `customer_id` in `MONTHLY_ELECTRICITY_BILL` |
| 4 | Electrical Appliance | Has alternatives | Energy-Saving Alternatives | 1 : N | Foreign key: `appliance_id` in `ENERGY_SAVING_ALTERNATIVE` |
| 5 | Appliance Consumption | Produces a calculated cost in | Appliance Electricity Cost (VIEW) | 1 : 1 | Derived result; no separate physical table or foreign key |

### Cardinality explanation

- **One-to-Many (1:N):** One customer can have multiple appliance-consumption records and multiple monthly bills. One electrical appliance can appear in multiple consumption records and can have multiple suggested energy-saving alternatives. Each child record refers to one parent record through its foreign key.
- **One-to-One (1:1):** Each appliance-consumption record produces one corresponding row in the appliance electricity cost view. The view joins each consumption record to its referenced appliance and calculates its monthly cost.

## Calculated data

The report's **Appliance Electricity Cost Table** is implemented in the Oracle SQL script as the view `APPLIANCE_ELECTRICITY_COST_V`, rather than as a separate physical table:

`Monthly Cost = Monthly Use (kWh) × Rate per kWh`

Likewise, monthly usage is calculated using:

`Monthly kWh = (Power (W) × Hours per Day × Days Used) ÷ 1000`

The project therefore has six data sections as presented in the report: five physical Oracle tables and one calculated cost view. If the instructor requires all six sections to be physical tables, the calculated cost section can be implemented as a separate table according to the course requirements.
