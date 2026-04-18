# IMBA ER Diagram

```mermaid
erDiagram
    orders {
        bigint order_id PK
        bigint user_id
        string eval_set
        bigint order_number
        bigint order_dow
        bigint order_hour_of_day
        double days_since_prior_order
    }

    order_products {
        bigint order_id FK
        bigint product_id FK
        bigint add_to_cart_order
        bigint reordered
    }

    products {
        bigint product_id PK
        string product_name
        bigint aisle_id FK
        bigint department_id FK
    }

    aisles {
        bigint aisle_id PK
        string aisle
    }

    departments {
        bigint department_id PK
        string department
    }

    orders ||--o{ order_products : "order_id"
    products ||--o{ order_products : "product_id"
    aisles ||--o{ products : "aisle_id"
    departments ||--o{ products : "department_id"
```