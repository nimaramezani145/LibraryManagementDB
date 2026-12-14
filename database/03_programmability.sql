CREATE OR ALTER VIEW dbo.vw_ActiveLoansSummary
AS
SELECT
    l.LoanId,
    m.FullName AS MemberName,
    m.Email AS MemberEmail,
    b.Title AS BookTitle,
    b.ISBN,
    a.FullName AS AuthorName,
    c.CategoryName,
    l.LoanDate,
    l.DueDate,
    CASE
        WHEN l.ReturnDate IS NULL AND l.DueDate < CAST(SYSUTCDATETIME() AS DATE)
            THEN DATEDIFF(DAY, l.DueDate, CAST(SYSUTCDATETIME() AS DATE))
        ELSE 0
    END AS DaysOverdue,
    l.FineAmount,
    l.Status
FROM dbo.Loans l
INNER JOIN dbo.Members m ON l.MemberId = m.MemberId
INNER JOIN dbo.Books b ON l.BookId = b.BookId
INNER JOIN dbo.Authors a ON b.AuthorId = a.AuthorId
INNER JOIN dbo.Categories c ON b.CategoryId = c.CategoryId
WHERE l.ReturnDate IS NULL;
GO

CREATE OR ALTER PROCEDURE dbo.usp_BorrowBook
    @BookId INT,
    @MemberId INT,
    @LoanDays INT = 14
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    IF @LoanDays <= 0
    BEGIN
        THROW 50001, 'LoanDays must be greater than zero.', 1;
    END

    IF NOT EXISTS (SELECT 1 FROM dbo.Members WHERE MemberId = @MemberId AND IsActive = 1)
    BEGIN
        THROW 50002, 'Member does not exist or is inactive.', 1;
    END

    BEGIN TRANSACTION;

    UPDATE dbo.Books
    SET AvailableCopies = AvailableCopies - 1
    WHERE BookId = @BookId
      AND AvailableCopies > 0;

    IF @@ROWCOUNT = 0
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50003, 'Book is not found or no copies are available.', 1;
    END

    DECLARE @LoanDate DATE = CAST(SYSUTCDATETIME() AS DATE);
    DECLARE @DueDate DATE = DATEADD(DAY, @LoanDays, @LoanDate);

    INSERT INTO dbo.Loans (BookId, MemberId, LoanDate, DueDate, Status)
    VALUES (@BookId, @MemberId, @LoanDate, @DueDate, N'Borrowed');

    COMMIT TRANSACTION;

    SELECT SCOPE_IDENTITY() AS NewLoanId, @LoanDate AS LoanDate, @DueDate AS DueDate;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_ReturnBook
    @LoanId INT,
    @DailyFine DECIMAL(10, 2) = 2.00
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;

    DECLARE @BookId INT;
    DECLARE @DueDate DATE;
    DECLARE @ReturnDate DATE = CAST(SYSUTCDATETIME() AS DATE);
    DECLARE @Fine DECIMAL(10, 2) = 0.00;

    SELECT
        @BookId = BookId,
        @DueDate = DueDate
    FROM dbo.Loans
    WHERE LoanId = @LoanId
      AND ReturnDate IS NULL;

    IF @BookId IS NULL
    BEGIN
        THROW 50004, 'Active loan record not found or book already returned.', 1;
    END

    IF @ReturnDate > @DueDate
    BEGIN
        SET @Fine = DATEDIFF(DAY, @DueDate, @ReturnDate) * @DailyFine;
    END

    BEGIN TRANSACTION;

    UPDATE dbo.Loans
    SET ReturnDate = @ReturnDate,
        FineAmount = @Fine,
        Status = N'Returned'
    WHERE LoanId = @LoanId;

    UPDATE dbo.Books
    SET AvailableCopies = AvailableCopies + 1
    WHERE BookId = @BookId;

    COMMIT TRANSACTION;

    SELECT @LoanId AS LoanId, @ReturnDate AS ReturnDate, @Fine AS FineAmount;
END;
GO