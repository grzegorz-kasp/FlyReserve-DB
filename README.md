# FlyReserve-DB

A relational database system designed to back a commercial airline reservation platform. Built with PostgreSQL, focusing on data integrity, automated audit logging, and efficient business logic distribution.

> **Status:** Work in Progress (Core architecture & automation complete, business procedures under development).

---

## Architecture & Features

The project is structured according to professional database development practices, ensuring strict separation of concerns:

* **`schema/`**: Clean DDL scripts establishing the core entities (`customer`, `flight`, `booking`, `ticket`, etc.) with strict foreign key constraints and cascades.
* **`data/`**: Optimized seed scripts generating complex test data distributions (aircraft capacities, dynamic seats generation, randomized flights mapping).
* **`logic/`**: Procedural code including automated triggers and core business logic.

### Completed Automations
* **Dynamic Price Auditing:** A post-update database trigger (`trg_log_price_change`) that automatically monitors the `flight` table. Any adjustments to historical pricing are seamlessly written to an independent `price_log` audit table for business transparency.
* **Quality Assurance:** The entire codebase is strictly linted and formatted using `sqlfluff` to ensure production-grade SQL standards.

---

## Tech Stack

* **Database:** PostgreSQL 15+
* **Linter/Formatter:** `sqlfluff` (ANSI SQL / PLpgSQL standards compliance)

---

## How to Run Locally

To setup the database environment locally, execute the scripts in the following precise order to preserve foreign key constraints and object dependencies:

1. Create the tables structure:
   ```bash
   psql -U your_user -d your_db -f schema/create_tables.sql