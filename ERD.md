# Logical ER Diagram

This is a **proposed logical ERD** based on the sample tables in the project PDF. The PDF does not provide a formal SQL schema or explicitly list all foreign-key columns, so the relationships below make the implied links visible for database design.

```mermaid
erDiagram
    CUSTOMER ||--o{ APPLIANCE_CONSUMPTION : records
    ELECTRICAL_APPLIANCE ||--o{ APPLIANCE_CONSUMPTION : is_used_in
    CUSTOMER ||--o{ MONTHLY_ELECTRICITY_BILL : receives
    ELECTRICAL_APPLIANCE ||--o{ ENERGY_SAVING_ALTERNATIVE : has_alternative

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
```

## Relationship explanation

- **Customer to Appliance Consumption:** one customer can have multiple appliance-consumption records; each record belongs to one customer.
- **Electrical Appliance to Appliance Consumption:** one appliance type can appear in many consumption records; each record refers to one appliance.
- **Customer to Monthly Electricity Bill:** one customer can receive multiple monthly bills; each bill belongs to one customer.
- **Electrical Appliance to Energy-Saving Alternative:** one appliance can have one or more suggested alternatives.

## Calculated data

The report's **Appliance Electricity Cost Table** is treated here as a calculated result rather than a separate core entity:

`Monthly Cost = Monthly Use (kWh) × Rate per kWh`

Likewise, monthly usage is calculated using:

`Monthly kWh = (Power (W) × Hours per Day × Days Used) ÷ 1000`

If the instructor requires every report table to appear as a physical database table, the calculated cost section can be implemented as a SQL view or a separate table according to the course requirements.
