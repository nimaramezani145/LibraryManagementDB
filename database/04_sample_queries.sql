SELECT * FROM dbo.vw_ActiveLoansSummary;

EXEC dbo.usp_BorrowBook @BookId = 4, @MemberId = 1, @LoanDays = 14;
EXEC dbo.usp_ReturnBook @LoanId = 1;

SELECT * FROM dbo.vw_ActiveLoansSummary;