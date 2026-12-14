CREATE TABLE dbo.Authors (
    AuthorId INT IDENTITY(1,1) NOT NULL,
    FullName NVARCHAR(150) NOT NULL,
    Country NVARCHAR(80) NULL,
    BirthYear SMALLINT NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Authors_CreatedAt DEFAULT SYSUTCDATETIME(),
    CONSTRAINT PK_Authors PRIMARY KEY CLUSTERED (AuthorId),
    CONSTRAINT CK_Authors_BirthYear CHECK (BirthYear IS NULL OR (BirthYear >= 1000 AND BirthYear <= YEAR(SYSUTCDATETIME())))
);

CREATE TABLE dbo.Categories (
    CategoryId INT IDENTITY(1,1) NOT NULL,
    CategoryName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(300) NULL,
    CONSTRAINT PK_Categories PRIMARY KEY CLUSTERED (CategoryId),
    CONSTRAINT UQ_Categories_CategoryName UNIQUE (CategoryName)
);

CREATE TABLE dbo.Books (
    BookId INT IDENTITY(1,1) NOT NULL,
    ISBN VARCHAR(20) NOT NULL,
    Title NVARCHAR(200) NOT NULL,
    AuthorId INT NOT NULL,
    CategoryId INT NOT NULL,
    PublishYear SMALLINT NULL,
    TotalCopies INT NOT NULL CONSTRAINT DF_Books_TotalCopies DEFAULT 1,
    AvailableCopies INT NOT NULL CONSTRAINT DF_Books_AvailableCopies DEFAULT 1,
    ShelfLocation NVARCHAR(40) NULL,
    CreatedAt DATETIME2(0) NOT NULL CONSTRAINT DF_Books_CreatedAt DEFAULT SYSUTCDATETIME(),
    CONSTRAINT PK_Books PRIMARY KEY CLUSTERED (BookId),
    CONSTRAINT UQ_Books_ISBN UNIQUE (ISBN),
    CONSTRAINT FK_Books_Authors FOREIGN KEY (AuthorId) REFERENCES dbo.Authors (AuthorId),
    CONSTRAINT FK_Books_Categories FOREIGN KEY (CategoryId) REFERENCES dbo.Categories (CategoryId),
    CONSTRAINT CK_Books_Copies CHECK (TotalCopies >= 0 AND AvailableCopies >= 0 AND AvailableCopies <= TotalCopies),
    CONSTRAINT CK_Books_PublishYear CHECK (PublishYear IS NULL OR (PublishYear >= 1400 AND PublishYear <= YEAR(SYSUTCDATETIME())))
);

CREATE TABLE dbo.Members (
    MemberId INT IDENTITY(1,1) NOT NULL,
    FullName NVARCHAR(150) NOT NULL,
    Email VARCHAR(150) NOT NULL,
    Phone VARCHAR(25) NULL,
    MembershipDate DATE NOT NULL CONSTRAINT DF_Members_MembershipDate DEFAULT CAST(SYSUTCDATETIME() AS DATE),
    IsActive BIT NOT NULL CONSTRAINT DF_Members_IsActive DEFAULT 1,
    CONSTRAINT PK_Members PRIMARY KEY CLUSTERED (MemberId),
    CONSTRAINT UQ_Members_Email UNIQUE (Email)
);

CREATE TABLE dbo.Loans (
    LoanId INT IDENTITY(1,1) NOT NULL,
    BookId INT NOT NULL,
    MemberId INT NOT NULL,
    LoanDate DATE NOT NULL CONSTRAINT DF_Loans_LoanDate DEFAULT CAST(SYSUTCDATETIME() AS DATE),
    DueDate DATE NOT NULL,
    ReturnDate DATE NULL,
    FineAmount DECIMAL(10, 2) NOT NULL CONSTRAINT DF_Loans_FineAmount DEFAULT 0.00,
    Status NVARCHAR(20) NOT NULL CONSTRAINT DF_Loans_Status DEFAULT N'Borrowed',
    CONSTRAINT PK_Loans PRIMARY KEY CLUSTERED (LoanId),
    CONSTRAINT FK_Loans_Books FOREIGN KEY (BookId) REFERENCES dbo.Books (BookId),
    CONSTRAINT FK_Loans_Members FOREIGN KEY (MemberId) REFERENCES dbo.Members (MemberId),
    CONSTRAINT CK_Loans_Dates CHECK (DueDate >= LoanDate AND (ReturnDate IS NULL OR ReturnDate >= LoanDate)),
    CONSTRAINT CK_Loans_Status CHECK (Status IN (N'Borrowed', N'Returned', N'Overdue')),
    CONSTRAINT CK_Loans_FineAmount CHECK (FineAmount >= 0)
);

CREATE NONCLUSTERED INDEX IX_Books_Title ON dbo.Books (Title);
CREATE NONCLUSTERED INDEX IX_Loans_MemberId_Status ON dbo.Loans (MemberId, Status);
CREATE NONCLUSTERED INDEX IX_Loans_DueDate ON dbo.Loans (DueDate) WHERE ReturnDate IS NULL;