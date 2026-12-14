<div align="center">

# 📚 Library Management System (SQL Server)

**A clean, normalized relational database schema and T-SQL programmability suite for managing library operations.**

![SQL Server](https://img.shields.io/badge/Microsoft%20SQL%20Server-CC2927?style=for-the-badge&logo=microsoft%20sql%20server&logoColor=white)
![T-SQL](https://img.shields.io/badge/T--SQL-Database-blue?style=for-the-badge)
![Status](https://img.shields.io/badge/Status-Completed-success?style=for-the-badge)

</div>

---

## ✨ Key Features

- **Normalized Relational Design (3NF):** Structured tables with primary/foreign keys, `UNIQUE`, and `CHECK` constraints to enforce data integrity.
- **Performance Indexing:** Targeted non-clustered and filtered indexes for fast book searches and overdue loan tracking.
- **Reporting Views:** Ready-to-query view (`vw_ActiveLoansSummary`) calculating active loans and overdue days dynamically.
- **ACID-Compliant Stored Procedures:** Safe borrowing and returning workflows using `BEGIN TRANSACTION` and `XACT_ABORT` with automatic inventory updates and late-fee calculation.

---

## 🗂️ Project Structure

| File | Description |
| :--- | :--- |
| `database/01_schema.sql` | Creates all tables (`Authors`, `Categories`, `Books`, `Members`, `Loans`), constraints, and indexes. |
| `database/02_seed_data.sql` | Inserts realistic sample records for testing and demonstration. |
| `database/03_programmability.sql` | Defines reporting views and transactional stored procedures. |
| `database/04_sample_queries.sql` | Contains example `SELECT` and `EXEC` statements to test the database. |

---

## 🗄️ Entity-Relationship Diagram (ERD)

```mermaid
erDiagram
    AUTHORS ||--o{ BOOKS : writes
    CATEGORIES ||--o{ BOOKS : classifies
    BOOKS ||--o{ LOANS : loaned_in
    MEMBERS ||--o{ LOANS : borrows

    AUTHORS {
        int AuthorId PK
        nvarchar FullName
        nvarchar Country
        smallint BirthYear
    }
    CATEGORIES {
        int CategoryId PK
        nvarchar CategoryName
        nvarchar Description
    }
    BOOKS {
        int BookId PK
        varchar ISBN UK
        nvarchar Title
        int AuthorId FK
        int CategoryId FK
        int TotalCopies
        int AvailableCopies
        nvarchar ShelfLocation
    }
    MEMBERS {
        int MemberId PK
        nvarchar FullName
        varchar Email UK
        date MembershipDate
        bit IsActive
    }
    LOANS {
        int LoanId PK
        int BookId FK
        int MemberId FK
        date LoanDate
        date DueDate
        date ReturnDate
        decimal FineAmount
        nvarchar Status
    }
```

---

## ⚙️ Database Objects Overview

### 📊 Reporting View
- **`dbo.vw_ActiveLoansSummary`**: Joins `Loans`, `Members`, `Books`, `Authors`, and `Categories` to display all currently borrowed books along with calculated `DaysOverdue` and accrued fines.

### 🔄 Stored Procedures
- **`dbo.usp_BorrowBook`** (`@BookId`, `@MemberId`, `@LoanDays = 14`): Validates member status and copy availability, decrements `AvailableCopies`, and creates a new loan record inside an atomic transaction.
- **`dbo.usp_ReturnBook`** (`@LoanId`, `@DailyFine = 2.00`): Marks an active loan as `Returned`, calculates late fines automatically if past `DueDate`, and restores `AvailableCopies`.

---

## 🚀 Quick Start

1. Open **SQL Server Management Studio (SSMS)** or **Azure Data Studio**.
2. Create a new database (e.g., `LibraryManagementDB`) and switch to it (`USE LibraryManagementDB;`).
3. Execute the scripts inside `database/` in numerical order (`01` → `04`).
