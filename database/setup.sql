-- CivicLens 2.0: creates the CivicLensDB database, its tables, its stored procedures
-- and made-up demo data. Open it in SQL Server Management Studio and press Execute.
--
-- It never changes an existing database: if CivicLensDB is already there, it stops.

USE master;
GO

IF DB_ID(N'CivicLensDB') IS NOT NULL
BEGIN
    RAISERROR (N'CivicLensDB already exists, so nothing was changed.', 16, 1);
    SET NOEXEC ON;
END
GO

CREATE DATABASE CivicLensDB COLLATE SQL_Latin1_General_CP1_CI_AS;
GO

USE CivicLensDB;
GO

IF DB_NAME() <> N'CivicLensDB'
BEGIN
    RAISERROR (N'CivicLensDB could not be created, so setup stopped.', 16, 1);
    SET NOEXEC ON;
END
GO

CREATE TABLE [dbo].[Categories] (
    [CategoryId] INT IDENTITY(1,1) NOT NULL,
    [CategoryName] NVARCHAR(50) NOT NULL,
    CONSTRAINT [PK_Categories] PRIMARY KEY ([CategoryId]),
    CONSTRAINT [UQ_Categories_CategoryName] UNIQUE ([CategoryName])
);
GO

CREATE TABLE [dbo].[Locations] (
    [LocationId] INT IDENTITY(1,1) NOT NULL,
    [District] NVARCHAR(100) NULL,
    [City] NVARCHAR(100) NULL,
    [Area] NVARCHAR(100) NULL,
    CONSTRAINT [PK_Locations] PRIMARY KEY ([LocationId])
);
GO

CREATE TABLE [dbo].[Roles] (
    [RoleId] INT IDENTITY(1,1) NOT NULL,
    [RoleName] NVARCHAR(50) NOT NULL,
    CONSTRAINT [PK_Roles] PRIMARY KEY ([RoleId]),
    CONSTRAINT [UQ_Roles_RoleName] UNIQUE ([RoleName])
);
GO

CREATE TABLE [dbo].[Users] (
    [UserId] INT IDENTITY(1,1) NOT NULL,
    [FullName] NVARCHAR(150) NOT NULL,
    [Email] NVARCHAR(150) NULL,
    [Phone] NVARCHAR(50) NULL,
    [AddressLine] NVARCHAR(200) NULL,
    [RoleId] INT NOT NULL,
    [ApprovalStatus] NVARCHAR(20) NOT NULL DEFAULT ('Pending'),
    [CreatedAt] DATETIME2 NOT NULL DEFAULT (sysutcdatetime()),
    [ApprovedAt] DATETIME2 NULL,
    [ApprovedByAdminId] INT NULL,
    [IsActive] BIT NOT NULL DEFAULT ((1)),
    [IsDeleted] BIT NOT NULL DEFAULT ((0)),
    CONSTRAINT [PK_Users] PRIMARY KEY ([UserId]),
    CONSTRAINT [UQ_Users_Email] UNIQUE ([Email]),
    CONSTRAINT [FK_Users_RoleId] FOREIGN KEY ([RoleId]) REFERENCES [dbo].[Roles] ([RoleId]),
    CONSTRAINT [FK_Users_ApprovedByAdminId] FOREIGN KEY ([ApprovedByAdminId]) REFERENCES [dbo].[Users] ([UserId])
);
GO

CREATE TABLE [dbo].[Complaints] (
    [ComplaintId] INT IDENTITY(1,1) NOT NULL,
    [CreatedByUserId] INT NOT NULL,
    [Title] NVARCHAR(200) NOT NULL,
    [Description] NVARCHAR(MAX) NULL,
    [CategoryId] INT NOT NULL,
    [LocationId] INT NULL,
    [Priority] NVARCHAR(20) NOT NULL DEFAULT ('Normal'),
    [Status] NVARCHAR(20) NOT NULL DEFAULT ('New'),
    [CreatedAt] DATETIME2 NOT NULL DEFAULT (sysutcdatetime()),
    CONSTRAINT [PK_Complaints] PRIMARY KEY ([ComplaintId]),
    CONSTRAINT [FK_Complaints_CreatedByUserId] FOREIGN KEY ([CreatedByUserId]) REFERENCES [dbo].[Users] ([UserId]),
    CONSTRAINT [FK_Complaints_CategoryId] FOREIGN KEY ([CategoryId]) REFERENCES [dbo].[Categories] ([CategoryId]),
    CONSTRAINT [FK_Complaints_LocationId] FOREIGN KEY ([LocationId]) REFERENCES [dbo].[Locations] ([LocationId])
);
GO

CREATE TABLE [dbo].[Conversations] (
    [ConversationId] INT IDENTITY(1,1) NOT NULL,
    [Title] NVARCHAR(200) NOT NULL,
    [ComplaintId] INT NULL,
    [CreatedAt] DATETIME2 NOT NULL DEFAULT (sysutcdatetime()),
    CONSTRAINT [PK_Conversations] PRIMARY KEY ([ConversationId]),
    CONSTRAINT [FK_Conversations_ComplaintId] FOREIGN KEY ([ComplaintId]) REFERENCES [dbo].[Complaints] ([ComplaintId])
);
GO

CREATE TABLE [dbo].[Logins] (
    [LoginId] INT IDENTITY(1,1) NOT NULL,
    [UserId] INT NOT NULL,
    [Username] NVARCHAR(100) NOT NULL,
    [Password] NVARCHAR(200) NOT NULL,
    [IsLocked] BIT NOT NULL DEFAULT ((0)),
    CONSTRAINT [PK_Logins] PRIMARY KEY ([LoginId]),
    CONSTRAINT [UQ_Logins_Username] UNIQUE ([Username]),
    CONSTRAINT [UQ_Logins_UserId] UNIQUE ([UserId]),
    CONSTRAINT [FK_Logins_UserId] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([UserId])
);
GO

CREATE TABLE [dbo].[NewsfeedComments] (
    [CommentId] INT IDENTITY(1,1) NOT NULL,
    [ComplaintId] INT NOT NULL,
    [UserId] INT NOT NULL,
    [CommentText] NVARCHAR(1000) NOT NULL,
    [CreatedAt] DATETIME2 NOT NULL DEFAULT (sysutcdatetime()),
    [IsDeleted] BIT NOT NULL DEFAULT ((0)),
    CONSTRAINT [PK_NewsfeedComments] PRIMARY KEY ([CommentId]),
    CONSTRAINT [FK_Comment_Complaint] FOREIGN KEY ([ComplaintId]) REFERENCES [dbo].[Complaints] ([ComplaintId]),
    CONSTRAINT [FK_Comment_User] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([UserId])
);
GO

CREATE TABLE [dbo].[StatusHistory] (
    [StatusHistoryId] INT IDENTITY(1,1) NOT NULL,
    [ComplaintId] INT NOT NULL,
    [OldStatus] NVARCHAR(20) NULL,
    [NewStatus] NVARCHAR(20) NOT NULL,
    [Note] NVARCHAR(400) NULL,
    [ChangedByUserId] INT NOT NULL,
    [ChangedAt] DATETIME2 NOT NULL DEFAULT (sysutcdatetime()),
    CONSTRAINT [PK_StatusHistory] PRIMARY KEY ([StatusHistoryId]),
    CONSTRAINT [FK_StatusHistory_ComplaintId] FOREIGN KEY ([ComplaintId]) REFERENCES [dbo].[Complaints] ([ComplaintId]),
    CONSTRAINT [FK_StatusHistory_ChangedByUserId] FOREIGN KEY ([ChangedByUserId]) REFERENCES [dbo].[Users] ([UserId])
);
GO

CREATE TABLE [dbo].[Assignments] (
    [AssignmentId] INT IDENTITY(1,1) NOT NULL,
    [ComplaintId] INT NOT NULL,
    [AssigneeUserId] INT NOT NULL,
    [AssignedByUserId] INT NOT NULL,
    [Note] NVARCHAR(400) NULL,
    [IsActive] BIT NOT NULL DEFAULT ((1)),
    [AssignedAt] DATETIME2 NOT NULL DEFAULT (sysutcdatetime()),
    CONSTRAINT [PK_Assignments] PRIMARY KEY ([AssignmentId]),
    CONSTRAINT [FK_Assignments_ComplaintId] FOREIGN KEY ([ComplaintId]) REFERENCES [dbo].[Complaints] ([ComplaintId]),
    CONSTRAINT [FK_Assignments_AssigneeUserId] FOREIGN KEY ([AssigneeUserId]) REFERENCES [dbo].[Users] ([UserId]),
    CONSTRAINT [FK_Assignments_AssignedByUserId] FOREIGN KEY ([AssignedByUserId]) REFERENCES [dbo].[Users] ([UserId])
);
GO

CREATE TABLE [dbo].[ComplaintMedia] (
    [MediaId] INT IDENTITY(1,1) NOT NULL,
    [ComplaintId] INT NOT NULL,
    [FilePath] NVARCHAR(300) NOT NULL,
    [MediaType] NVARCHAR(20) NOT NULL DEFAULT ('Image'),
    [ThumbnailPath] NVARCHAR(300) NULL,
    [IsPrimary] BIT NOT NULL DEFAULT ((0)),
    [SortOrder] INT NOT NULL DEFAULT ((0)),
    [CreatedAt] DATETIME2 NOT NULL DEFAULT (sysutcdatetime()),
    CONSTRAINT [PK_ComplaintMedia] PRIMARY KEY ([MediaId]),
    CONSTRAINT [FK_ComplaintMedia_ComplaintId] FOREIGN KEY ([ComplaintId]) REFERENCES [dbo].[Complaints] ([ComplaintId])
);
GO

CREATE TABLE [dbo].[ComplaintMessages] (
    [MessageId] INT IDENTITY(1,1) NOT NULL,
    [ComplaintId] INT NOT NULL,
    [SenderUserId] INT NOT NULL,
    [ReceiverUserId] INT NULL,
    [MessageText] NVARCHAR(2000) NOT NULL,
    [SentAt] DATETIME2 NULL DEFAULT (sysutcdatetime()),
    [IsRead] BIT NULL DEFAULT ((0)),
    CONSTRAINT [PK_ComplaintMessages] PRIMARY KEY ([MessageId]),
    CONSTRAINT [FK_ComplaintMessages_ComplaintId] FOREIGN KEY ([ComplaintId]) REFERENCES [dbo].[Complaints] ([ComplaintId]),
    CONSTRAINT [FK_ComplaintMessages_SenderUserId] FOREIGN KEY ([SenderUserId]) REFERENCES [dbo].[Users] ([UserId]),
    CONSTRAINT [FK_ComplaintMessages_ReceiverUserId] FOREIGN KEY ([ReceiverUserId]) REFERENCES [dbo].[Users] ([UserId])
);
GO

CREATE TABLE [dbo].[ComplaintReactions] (
    [ReactionId] INT IDENTITY(1,1) NOT NULL,
    [ComplaintId] INT NOT NULL,
    [UserId] INT NOT NULL,
    [ReactionType] NVARCHAR(20) NOT NULL DEFAULT ('Like'),
    [CreatedAt] DATETIME2 NOT NULL DEFAULT (sysutcdatetime()),
    CONSTRAINT [PK_ComplaintReactions] PRIMARY KEY ([ReactionId]),
    CONSTRAINT [UQ_Reaction] UNIQUE ([ComplaintId], [UserId], [ReactionType]),
    CONSTRAINT [FK_Reaction_Complaint] FOREIGN KEY ([ComplaintId]) REFERENCES [dbo].[Complaints] ([ComplaintId]),
    CONSTRAINT [FK_Reaction_User] FOREIGN KEY ([UserId]) REFERENCES [dbo].[Users] ([UserId])
);
GO

CREATE PROCEDURE dbo.sp_GetComplaintComments
    @ComplaintId INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT
        nc.CommentId,
        nc.CommentText,
        nc.CreatedAt,
        u.FullName  AS AuthorName,
        r.RoleName  AS AuthorRole
    FROM NewsfeedComments nc
    JOIN Users u ON u.UserId = nc.UserId
    JOIN Roles r ON r.RoleId = u.RoleId
    WHERE nc.ComplaintId = @ComplaintId
      AND nc.IsDeleted   = 0
    ORDER BY nc.CreatedAt ASC;
END
GO

CREATE PROCEDURE dbo.sp_GetNewsfeed
    @PageSize  INT = 20,
    @Offset    INT = 0,
    @StatusFilter  NVARCHAR(50) = NULL,   -- NULL = all
    @CategoryFilter NVARCHAR(100) = NULL  -- NULL = all
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        c.ComplaintId,
        c.Title,
        c.Description,
        c.Status,
        c.Priority,
        c.CreatedAt,

        -- poster details
        u.FullName      AS PostedByName,
        r.RoleName      AS PostedByRole,

        -- category & location
        cat.CategoryName,
        ISNULL(l.District, '') + CASE WHEN l.City IS NOT NULL THEN ', ' + l.City ELSE '' END AS LocationLabel,

        -- reaction count
        ISNULL(react.TotalReactions, 0) AS TotalReactions,

        -- comment count
        ISNULL(cmt.TotalComments, 0)   AS TotalComments

    FROM Complaints c
    JOIN Users      u   ON u.UserId      = c.CreatedByUserId
    JOIN Roles      r   ON r.RoleId      = u.RoleId
    JOIN Categories cat ON cat.CategoryId = c.CategoryId
    LEFT JOIN Locations l ON l.LocationId = c.LocationId

    -- aggregate reactions
    LEFT JOIN (
        SELECT ComplaintId, COUNT(*) AS TotalReactions
        FROM ComplaintReactions
        GROUP BY ComplaintId
    ) react ON react.ComplaintId = c.ComplaintId

    -- aggregate comments
    LEFT JOIN (
        SELECT ComplaintId, COUNT(*) AS TotalComments
        FROM NewsfeedComments
        WHERE IsDeleted = 0
        GROUP BY ComplaintId
    ) cmt ON cmt.ComplaintId = c.ComplaintId

    WHERE
        (@StatusFilter   IS NULL OR c.Status         = @StatusFilter)
    AND (@CategoryFilter IS NULL OR cat.CategoryName = @CategoryFilter)

    ORDER BY c.CreatedAt DESC

    OFFSET @Offset ROWS
    FETCH NEXT @PageSize ROWS ONLY;
END
GO

CREATE PROCEDURE dbo.sp_ToggleReaction
    @ComplaintId  INT,
    @UserId       INT,
    @ReactionType NVARCHAR(20) = 'Like'
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1 FROM ComplaintReactions
        WHERE ComplaintId = @ComplaintId AND UserId = @UserId AND ReactionType = @ReactionType
    )
    BEGIN
        DELETE FROM ComplaintReactions
        WHERE ComplaintId = @ComplaintId AND UserId = @UserId AND ReactionType = @ReactionType;
        SELECT 'removed' AS Result;
    END
    ELSE
    BEGIN
        INSERT INTO ComplaintReactions (ComplaintId, UserId, ReactionType)
        VALUES (@ComplaintId, @UserId, @ReactionType);
        SELECT 'added' AS Result;
    END
END
GO

-- ---------------------------------------------------------------------------
-- Made-up demo data. Every demo account uses the password Demo1234.
-- ---------------------------------------------------------------------------

INSERT INTO dbo.Roles (RoleName) VALUES
    (N'Admin'), (N'Moderator'), (N'Police'), (N'Journalist'), (N'Citizen');

INSERT INTO dbo.Categories (CategoryName) VALUES
    (N'Roads'), (N'Water Supply'), (N'Waste Management'), (N'Public Safety'), (N'Robbery');

INSERT INTO dbo.Locations (District, City, Area) VALUES
    (N'Dhaka', N'Dhaka', N'Dhanmondi'),
    (N'Dhaka', N'Dhaka', N'Mohammadpur'),
    (N'Dhaka', N'Dhaka', N'Mohakhali'),
    (N'Chattogram', N'Chattogram', N'Pahartali'),
    (N'Bogura', N'Bogura', N'Kahaloo');
GO

INSERT INTO dbo.Users (FullName, Email, Phone, AddressLine, RoleId, ApprovalStatus, ApprovedAt)
SELECT N'System Admin', N'admin@example.com', N'00000000001', N'Dhaka', RoleId, N'Approved', SYSUTCDATETIME()
FROM dbo.Roles WHERE RoleName = N'Admin';
INSERT INTO dbo.Users (FullName, Email, Phone, AddressLine, RoleId, ApprovalStatus, ApprovedAt)
SELECT N'Moderator One', N'moderator@example.com', N'00000000002', N'Dhaka', RoleId, N'Approved', SYSUTCDATETIME()
FROM dbo.Roles WHERE RoleName = N'Moderator';
INSERT INTO dbo.Users (FullName, Email, Phone, AddressLine, RoleId, ApprovalStatus, ApprovedAt)
SELECT N'Officer One', N'police@example.com', N'00000000003', N'Dhaka', RoleId, N'Approved', SYSUTCDATETIME()
FROM dbo.Roles WHERE RoleName = N'Police';
INSERT INTO dbo.Users (FullName, Email, Phone, AddressLine, RoleId, ApprovalStatus, ApprovedAt)
SELECT N'Journalist One', N'journalist@example.com', N'00000000004', N'Dhaka', RoleId, N'Approved', SYSUTCDATETIME()
FROM dbo.Roles WHERE RoleName = N'Journalist';
INSERT INTO dbo.Users (FullName, Email, Phone, AddressLine, RoleId, ApprovalStatus, ApprovedAt)
SELECT N'Citizen One', N'citizen@example.com', N'00000000005', N'Dhaka', RoleId, N'Approved', SYSUTCDATETIME()
FROM dbo.Roles WHERE RoleName = N'Citizen';
INSERT INTO dbo.Users (FullName, Email, Phone, AddressLine, RoleId, ApprovalStatus, ApprovedAt)
SELECT N'Citizen Two', N'citizen2@example.com', N'00000000006', N'Dhaka', RoleId, N'Approved', SYSUTCDATETIME()
FROM dbo.Roles WHERE RoleName = N'Citizen';
GO

INSERT INTO dbo.Logins (UserId, Username, [Password])
SELECT u.UserId, v.Username, v.PasswordHash
FROM (VALUES
    (N'admin', N'PBKDF2$200000$0IzKEZEkRgtQYKKKxvOVrg==$xzUr2v19ULAg49k0UjndsJu0dLdj2LwP8f91y/l7sao='),
    (N'moderator', N'PBKDF2$200000$FyCH3hEL3+yYxVI/PkYXTw==$5WrWhGJv/+VYTnhPBuAlGCKWYpVDAg1eKb0ru9/Sb+4='),
    (N'police', N'PBKDF2$200000$bYP4qHw2KF1cq8mZSovpmA==$mFuAWF/hb4s0UkXUixP74kc3mt8p3yAcL1QSi3ywhoQ='),
    (N'journalist', N'PBKDF2$200000$rnL8Y3ywLL61SyvhTM1ZPg==$aNQY+F1zNqKPghe48vtZAlRfGPeQoVubP9N9ezBxmCQ='),
    (N'citizen', N'PBKDF2$200000$UFGqNj+SqbQu1jJbdJHGXw==$NFNXAtwdQTxWqMZCYgk/+djuR6OL6OoQhThxuc2fqbE='),
    (N'citizen2', N'PBKDF2$200000$if5M1ZVc7PYnbTw6pqwvbA==$QhttWuayHla+k9gGr2OJjPh3Ur7v+Tru7euiXwtZ6s0=')
) AS v (Username, PasswordHash)
JOIN dbo.Users u ON u.Email = v.Username + N'@example.com';
GO

DECLARE @moderator INT = (SELECT UserId FROM dbo.Logins WHERE Username = N'moderator');
DECLARE @police    INT = (SELECT UserId FROM dbo.Logins WHERE Username = N'police');
DECLARE @citizen   INT = (SELECT UserId FROM dbo.Logins WHERE Username = N'citizen');
DECLARE @citizen2  INT = (SELECT UserId FROM dbo.Logins WHERE Username = N'citizen2');
DECLARE @roads     INT = (SELECT CategoryId FROM dbo.Categories WHERE CategoryName = N'Roads');
DECLARE @waste     INT = (SELECT CategoryId FROM dbo.Categories WHERE CategoryName = N'Waste Management');
DECLARE @dhanmondi INT = (SELECT LocationId FROM dbo.Locations WHERE Area = N'Dhanmondi');
DECLARE @mohakhali INT = (SELECT LocationId FROM dbo.Locations WHERE Area = N'Mohakhali');
DECLARE @assigned  INT;
DECLARE @new       INT;

INSERT INTO dbo.Complaints (CreatedByUserId, Title, Description, CategoryId, LocationId, Priority, Status)
VALUES (@citizen, N'Broken road near the lake', N'A large hole in the road is dangerous for rickshaws at night.', @roads, @dhanmondi, N'High', N'Assigned');
SET @assigned = SCOPE_IDENTITY();

INSERT INTO dbo.Complaints (CreatedByUserId, Title, Description, CategoryId, LocationId, Priority, Status)
VALUES (@citizen2, N'Waste not collected for a week', N'The bins on the main road are overflowing.', @waste, @mohakhali, N'Normal', N'New');
SET @new = SCOPE_IDENTITY();

INSERT INTO dbo.Assignments (ComplaintId, AssigneeUserId, AssignedByUserId, Note)
VALUES (@assigned, @police, @moderator, N'Please check the road.');

INSERT INTO dbo.StatusHistory (ComplaintId, OldStatus, NewStatus, Note, ChangedByUserId) VALUES
    (@assigned, NULL, N'New', N'Complaint submitted', @citizen),
    (@assigned, N'New', N'Assigned', N'Please check the road.', @moderator),
    (@new, NULL, N'New', N'Complaint submitted', @citizen2);

INSERT INTO dbo.ComplaintMessages (ComplaintId, SenderUserId, MessageText)
VALUES (@assigned, @citizen, N'It is worse after rain.');

INSERT INTO dbo.NewsfeedComments (ComplaintId, UserId, CommentText)
VALUES (@assigned, @citizen2, N'I pass this road every day too.');
GO

SET NOEXEC OFF;
GO
