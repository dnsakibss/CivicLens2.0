-- Run once on CivicLensDB before using the version that hashes passwords.
-- A hashed password is about 90 characters, so the column must be able to hold it.
-- Existing passwords are kept; each one is replaced by its hash at the user's next login.
--
-- If this reports that an index or constraint depends on the column, drop that first.

USE CivicLensDB;
GO

ALTER TABLE dbo.Logins ALTER COLUMN [Password] NVARCHAR(255) NOT NULL;
GO
