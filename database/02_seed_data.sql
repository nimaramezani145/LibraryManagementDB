INSERT INTO dbo.Authors (FullName, Country, BirthYear)
VALUES
    (N'Robert C. Martin', N'USA', 1952),
    (N'Martin Kleppmann', N'UK', 1980),
    (N'Fyodor Dostoevsky', N'Russia', 1821),
    (N'George Orwell', N'UK', 1903);

INSERT INTO dbo.Categories (CategoryName, Description)
VALUES
    (N'Software Engineering', N'Clean code, architecture, and engineering practices'),
    (N'Distributed Systems', N'Databases, storage engines, and large-scale systems'),
    (N'Classic Literature', N'Timeless novels and literary classics'),
    (N'Dystopian Fiction', N'Speculative and political fiction');

INSERT INTO dbo.Books (ISBN, Title, AuthorId, CategoryId, PublishYear, TotalCopies, AvailableCopies, ShelfLocation)
VALUES
    ('978-0132350884', N'Clean Code', 1, 1, 2008, 5, 4, N'A-01'),
    ('978-1449373320', N'Designing Data-Intensive Applications', 2, 2, 2017, 4, 3, N'B-04'),
    ('978-0140449136', N'Crime and Punishment', 3, 3, 1866, 3, 2, N'C-12'),
    ('978-0451524935', N'1984', 4, 4, 1949, 4, 4, N'C-15');

INSERT INTO dbo.Members (FullName, Email, Phone, MembershipDate, IsActive)
VALUES
    (N'Ali Rezaei', 'ali.rezaei@example.com', '+905551112233', '2025-09-01', 1),
    (N'Sara Mohammadi', 'sara.mohammadi@example.com', '+905554445566', '2025-10-15', 1),
    (N'Kian Hosseini', 'kian.hosseini@example.com', NULL, '2026-01-10', 1);

INSERT INTO dbo.Loans (BookId, MemberId, LoanDate, DueDate, ReturnDate, FineAmount, Status)
VALUES
    (1, 1, '2026-12-01', '2026-12-15', NULL, 0.00, N'Borrowed'),
    (2, 2, '2026-11-20', '2026-12-04', NULL, 20.00, N'Overdue'),
    (3, 3, '2026-12-05', '2026-12-19', NULL, 0.00, N'Borrowed');