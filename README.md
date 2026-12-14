# Library Management System (SQL Server)

A relational database design and T-SQL script package for a library management system covering authors, categories, books, members, loans, reporting views, and transactional stored procedures.

## Project Structure

- `database/01_schema.sql`: Tables, primary/foreign keys, `CHECK` and `UNIQUE` constraints, and indexes.
- `database/02_seed_data.sql`: Sample records for testing and demonstration.
- `database/03_programmability.sql`: Reporting view (`vw_ActiveLoansSummary`) and stored procedures (`usp_BorrowBook`, `usp_ReturnBook`).
- `database/04_sample_queries.sql`: Ready-to-run queries for checking active loans, borrowing, and returning books.