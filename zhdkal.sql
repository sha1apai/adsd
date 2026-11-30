USE [master]
GO
/****** Object:  Database [ZheleznodorozhniyVokzal]    Script Date: 30.11.2026 17:44:36 ******/
CREATE DATABASE [ZheleznodorozhniyVokzal]
 CONTAINMENT = NONE
 ON  PRIMARY 
( NAME = N'ZheleznodorozhniyVokzal', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\DATA\ZheleznodorozhniyVokzal.mdf' , SIZE = 51200KB , MAXSIZE = 512000KB , FILEGROWTH = 10240KB )
 LOG ON 
( NAME = N'ZheleznodorozhniyVokzal_log', FILENAME = N'C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\DATA\ZheleznodorozhniyVokzal_log.ldf' , SIZE = 46080KB , MAXSIZE = 102400KB , FILEGROWTH = 5120KB )
GO
IF (1 = FULLTEXTSERVICEPROPERTY('IsFullTextInstalled'))
begin
EXEC [ZheleznodorozhniyVokzal].[dbo].[sp_fulltext_database] @action = 'enable'
end
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET ANSI_NULL_DEFAULT OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET ANSI_NULLS OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET ANSI_PADDING OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET ANSI_WARNINGS OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET ARITHABORT OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET AUTO_CLOSE ON 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET AUTO_SHRINK OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET AUTO_UPDATE_STATISTICS ON 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET CURSOR_CLOSE_ON_COMMIT OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET CURSOR_DEFAULT  GLOBAL 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET CONCAT_NULL_YIELDS_NULL OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET NUMERIC_ROUNDABORT OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET QUOTED_IDENTIFIER OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET RECURSIVE_TRIGGERS OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET  ENABLE_BROKER 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET AUTO_UPDATE_STATISTICS_ASYNC OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET DATE_CORRELATION_OPTIMIZATION OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET TRUSTWORTHY OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET ALLOW_SNAPSHOT_ISOLATION OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET PARAMETERIZATION SIMPLE 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET READ_COMMITTED_SNAPSHOT OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET HONOR_BROKER_PRIORITY OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET RECOVERY FULL 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET  MULTI_USER 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET PAGE_VERIFY CHECKSUM  
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET DB_CHAINING OFF 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET FILESTREAM( NON_TRANSACTED_ACCESS = OFF ) 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET TARGET_RECOVERY_TIME = 60 SECONDS 
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET DELAYED_DURABILITY = DISABLED 
GO
USE [ZheleznodorozhniyVokzal]
GO
/****** Object:  User [kassir_vokzal]    Script Date: 30.11.2026 17:44:36 ******/
CREATE USER [kassir_vokzal] FOR LOGIN [kassir_vokzal] WITH DEFAULT_SCHEMA=[dbo]
GO
/****** Object:  User [dispetcher_vokzal]    Script Date: 30.11.2026 17:44:36 ******/
CREATE USER [dispetcher_vokzal] FOR LOGIN [dispetcher_vokzal] WITH DEFAULT_SCHEMA=[dbo]
GO
/****** Object:  User [admin_vokzal]    Script Date: 30.11.2026 17:44:36 ******/
CREATE USER [admin_vokzal] FOR LOGIN [admin_vokzal] WITH DEFAULT_SCHEMA=[dbo]
GO
/****** Object:  DatabaseRole [kassir]    Script Date: 30.11.2026 17:44:36 ******/
CREATE ROLE [kassir]
GO
/****** Object:  DatabaseRole [dispetcher]    Script Date: 30.11.2026 17:44:36 ******/
CREATE ROLE [dispetcher]
GO
/****** Object:  DatabaseRole [admin]    Script Date: 30.11.2026 17:44:36 ******/
CREATE ROLE [admin]
GO
ALTER ROLE [kassir] ADD MEMBER [kassir_vokzal]
GO
ALTER ROLE [dispetcher] ADD MEMBER [dispetcher_vokzal]
GO
ALTER ROLE [admin] ADD MEMBER [admin_vokzal]
GO
/****** Object:  UserDefinedFunction [dbo].[fn_ParseFIO]    Script Date: 30.11.2026 17:44:36 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE FUNCTION [dbo].[fn_ParseFIO] (@FIO NVARCHAR(150))
RETURNS @tabl TABLE (Часть_ФИО NVARCHAR(50))
AS
BEGIN
    DECLARE @Str NVARCHAR(150), @Pos INT;
    SET @Str = (TRIM(@FIO));
    WHILE 1 > 0
    BEGIN SET @Pos = CHARINDEX(' ', @Str);
    IF @Pos > 0
		BEGIN INSERT INTO @tabl VALUES (TRIM(SUBSTRING(@Str, 1, @Pos)));
			SET @Str = TRIM(SUBSTRING(@Str, @Pos + 1, LEN(@Str)));
		END
		ELSE
		BEGIN
			INSERT INTO @tabl VALUES (@Str);
			BREAK;END END
    RETURN;
END;
GO
/****** Object:  UserDefinedFunction [dbo].[fn_StoimostSLgotoy]    Script Date: 30.11.2026 17:44:36 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE   FUNCTION [dbo].[fn_StoimostSLgotoy] (
    @Stoimost DECIMAL(10,2),
    @Lgota NVARCHAR(50) = NULL
)
RETURNS DECIMAL(10,2)
AS
BEGIN
    DECLARE @Skidka DECIMAL(5,2);
    SET @Skidka = CASE @Lgota
        WHEN 'Студент' THEN 0.20
        WHEN 'Пенсионер' THEN 0.25
        WHEN 'Инвалид' THEN 0.50
        WHEN 'Ветеран' THEN 0.30
        WHEN 'Дети' THEN 0.50
        ELSE NULL
    END;
    
    -- Если льгота не найдена, возвращаем NULL
    IF @Skidka IS NULL
        RETURN NULL;
    
    RETURN @Stoimost - (@Stoimost * @Skidka);
END;
GO
/****** Object:  Table [dbo].[Brigadi]    Script Date: 30.11.2026 17:44:36 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Brigadi](
	[ID_brigadi] [int] NOT NULL,
	[ID_poezda] [int] NOT NULL,
 CONSTRAINT [PK_Brigadi] PRIMARY KEY CLUSTERED 
(
	[ID_brigadi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Poezda]    Script Date: 30.11.2026 17:44:36 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Poezda](
	[ID_poezda] [int] IDENTITY(1,1) NOT NULL,
	[Data_vipuska] [date] NOT NULL,
	[Kol_vagonov] [int] NULL,
	[Tip_poezda] [varchar](50) NOT NULL,
 CONSTRAINT [PK_Poezda] PRIMARY KEY CLUSTERED 
(
	[ID_poezda] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Prodazhi]    Script Date: 30.11.2026 17:44:36 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Prodazhi](
	[ID_bileta] [int] NOT NULL,
	[Date_prodazhi] [datetime] NULL,
	[FIO_passazhira] [varchar](150) NOT NULL,
	[Passport_info] [varchar](50) NOT NULL,
	[ID_reysa] [int] NOT NULL,
	[Kol_billetov] [int] NULL,
	[Lgoti] [varchar](50) NULL,
	[Stoimost] [decimal](10, 2) NOT NULL,
 CONSTRAINT [PK_Prodazhi] PRIMARY KEY CLUSTERED 
(
	[ID_bileta] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Rabotniki]    Script Date: 30.11.2026 17:44:36 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Rabotniki](
	[ID_Rabotnika] [int] NOT NULL,
	[Familia] [varchar](50) NOT NULL,
	[Name] [varchar](50) NOT NULL,
	[Otchestvo] [varchar](50) NOT NULL,
	[Data_rozhdenia] [date] NOT NULL,
	[Data_postuplenia] [date] NULL,
	[Stazh]  AS (case when [Data_postuplenia] IS NOT NULL then datediff(year,[Data_postuplenia],getdate())  end),
	[Dolzhnost] [varchar](50) NULL,
	[Gender] [varchar](10) NULL,
	[Address] [varchar](100) NULL,
	[Gorod] [varchar](50) NULL,
	[Telefon] [varchar](20) NOT NULL,
 CONSTRAINT [PK_Rabotniki] PRIMARY KEY CLUSTERED 
(
	[ID_Rabotnika] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Raspisanie]    Script Date: 30.11.2026 17:44:36 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Raspisanie](
	[ID_reysa] [int] IDENTITY(1,1) NOT NULL,
	[ID_poezda] [int] NOT NULL,
	[Data_otprav] [date] NOT NULL,
	[Otprav_time] [time](0) NOT NULL,
	[Mesto_otprav] [varchar](100) NOT NULL,
	[Data_prib] [date] NOT NULL,
	[Prib_time] [time](0) NOT NULL,
	[Mesto_prib] [varchar](100) NOT NULL,
 CONSTRAINT [PK_Raspisanie] PRIMARY KEY CLUSTERED 
(
	[ID_reysa] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Sostav_Brigad]    Script Date: 30.11.2026 17:44:36 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Sostav_Brigad](
	[ID_Rabotnika] [int] NOT NULL,
	[ID_brigadi] [int] NOT NULL,
 CONSTRAINT [PK_Sostav_Brigad] PRIMARY KEY CLUSTERED 
(
	[ID_Rabotnika] ASC,
	[ID_brigadi] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  View [dbo].[brigadi_k_tipu_poezda]    Script Date: 30.11.2026 17:44:36 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE VIEW [dbo].[brigadi_k_tipu_poezda]
AS
SELECT   b.ID_brigadi AS идентификатор_бригады, p.ID_poezda AS идентификатор_поезда, p.Tip_poezda, p.Kol_vagonov AS количество_вагонов
FROM      dbo.Brigadi AS b INNER JOIN
                dbo.Poezda AS p ON b.ID_poezda = p.ID_poezda
GO
/****** Object:  View [dbo].[itog_summa_prodazh]    Script Date: 30.11.2026 17:44:36 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE VIEW [dbo].[itog_summa_prodazh]
AS
SELECT   p.ID_bileta AS идентификатор_билета, p.FIO_passazhira AS ФИО_пассажира, r.Mesto_otprav + ' - ' + r.Mesto_prib AS маршрут, p.Stoimost AS стоимость_за_1, p.Kol_billetov AS кол_билетов, 
                p.Stoimost * p.Kol_billetov AS итоговая_сумма
FROM      dbo.Prodazhi AS p INNER JOIN
                dbo.Raspisanie AS r ON p.ID_reysa = r.ID_reysa
GO
/****** Object:  View [dbo].[kol_rabotnikov_na_dolzhnosti]    Script Date: 30.11.2026 17:44:36 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE VIEW [dbo].[kol_rabotnikov_na_dolzhnosti] as
SELECT Dolzhnost, COUNT(*) AS количество_работников
FROM Rabotniki
GROUP BY Dolzhnost;
GO
/****** Object:  View [dbo].[summa_po_lgotam]    Script Date: 30.11.2026 17:44:36 ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE VIEW [dbo].[summa_po_lgotam]
AS
SELECT   ISNULL(Lgoti, 'Без льготы') AS категория_льгот, SUM(Kol_billetov) AS количество_билетов, SUM(Stoimost) AS общая_сумма
FROM      dbo.Prodazhi
GROUP BY Lgoti
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (2, 31)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (3, 4)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (4, 11)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (5, 3)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (6, 10)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (7, 12)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (8, 5)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (9, 6)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (10, 7)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (11, 13)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (12, 8)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (13, 9)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (14, 14)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (15, 15)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (16, 16)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (17, 17)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (18, 18)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (19, 19)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (20, 20)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (21, 21)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (22, 22)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (23, 23)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (24, 24)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (25, 25)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (26, 28)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (27, 27)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (28, 1)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (29, 2)
GO
INSERT [dbo].[Brigadi] ([ID_brigadi], [ID_poezda]) VALUES (30, 32)
GO
SET IDENTITY_INSERT [dbo].[Poezda] ON 
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (1, CAST(N'2009-03-01' AS Date), 8, N'Высокоскоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (2, CAST(N'2013-07-22' AS Date), 12, N'Скоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (3, CAST(N'2015-11-08' AS Date), 8, N'Высокоскоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (4, CAST(N'2008-01-30' AS Date), 18, N'Общий')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (5, CAST(N'2013-05-17' AS Date), 14, N'Скоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (6, CAST(N'2018-09-25' AS Date), 10, N'Высокоскоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (7, CAST(N'2003-06-12' AS Date), 20, N'Общий')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (8, CAST(N'2016-02-28' AS Date), 12, N'Скоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (9, CAST(N'2020-12-01' AS Date), 8, N'Высокоскоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (10, CAST(N'2007-08-14' AS Date), 16, N'Общий')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (11, CAST(N'2013-04-03' AS Date), 14, N'Скоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (12, CAST(N'2019-10-19' AS Date), 8, N'Высокоскоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (13, CAST(N'2004-07-07' AS Date), 22, N'Общий')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (14, CAST(N'2013-03-21' AS Date), 12, N'Скоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (15, CAST(N'2021-06-15' AS Date), 8, N'Высокоскоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (16, CAST(N'2006-11-11' AS Date), 18, N'Общий')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (17, CAST(N'2014-08-09' AS Date), 14, N'Скоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (18, CAST(N'2022-01-30' AS Date), 8, N'Высокоскоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (19, CAST(N'2009-05-23' AS Date), 20, N'Общий')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (20, CAST(N'2017-12-05' AS Date), 10, N'Скоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (21, CAST(N'2023-03-18' AS Date), 6, N'Высокоскоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (22, CAST(N'2002-09-27' AS Date), 24, N'Общий')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (23, CAST(N'2015-07-14' AS Date), 12, N'Скоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (24, CAST(N'2020-04-22' AS Date), 8, N'Высокоскоростной')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (25, CAST(N'2001-12-31' AS Date), 16, N'Общий')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (27, CAST(N'2026-11-26' AS Date), 21, N'Общий')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (28, CAST(N'2026-11-27' AS Date), 12, N'Общий')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (31, CAST(N'2026-11-27' AS Date), 10, N'Общий')
GO
INSERT [dbo].[Poezda] ([ID_poezda], [Data_vipuska], [Kol_vagonov], [Tip_poezda]) VALUES (32, CAST(N'2026-11-29' AS Date), 8, N'Высокоскоростной')
GO
SET IDENTITY_INSERT [dbo].[Poezda] OFF
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (1, CAST(N'2025-01-05T00:00:00.000' AS DateTime), N'Кириллов Иван Степанович', N'4512 123456', 1, 1, NULL, CAST(12625.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (2, CAST(N'2025-01-06T00:00:00.000' AS DateTime), N'Носова Анастасия Олеговна', N'7823 654321', 2, 1, N'Студент', CAST(825.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (4, CAST(N'2025-01-08T00:00:00.000' AS DateTime), N'Романова Виктория Сергеевна', N'3312 345678', 4, 1, N'Пенсионер', CAST(3208.33 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (8, CAST(N'2025-01-10T00:00:00.000' AS DateTime), N'Гусева Марина Павловна', N'8956 432198', 8, 1, N'Студент', CAST(675.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (9, CAST(N'2025-01-10T00:00:00.000' AS DateTime), N'Кравцов Олег Витальевич', N'1123 876543', 9, 1, NULL, CAST(625.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (10, CAST(N'2025-01-11T00:00:00.000' AS DateTime), N'Антонова Ксения Дмитриевна', N'3478 210987', 10, 1, N'Инвалид', CAST(2175.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (11, CAST(N'2025-01-12T00:00:00.000' AS DateTime), N'Мельников Юрий Александрович', N'5589 654012', 11, 1, NULL, CAST(8916.67 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (12, CAST(N'2025-01-13T00:00:00.000' AS DateTime), N'Степанова Екатерина Ивановна', N'7701 098765', 12, 2, NULL, CAST(18250.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (13, CAST(N'2025-01-14T00:00:00.000' AS DateTime), N'Никифоров Василий Петрович', N'9012 345123', 13, 1, N'Ветеран', CAST(3875.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (14, CAST(N'2025-01-15T00:00:00.000' AS DateTime), N'Осипова Вера Константиновна', N'2234 678901', 14, 1, N'Студент', CAST(675.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (15, CAST(N'2025-01-15T00:00:00.000' AS DateTime), N'Панков Станислав Михайлович', N'4456 234567', 15, 1, NULL, CAST(500.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (16, CAST(N'2025-01-16T00:00:00.000' AS DateTime), N'Рыбакова Нина Геннадьевна', N'6678 890123', 16, 1, N'Пенсионер', CAST(7043.75 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (17, CAST(N'2025-01-17T00:00:00.000' AS DateTime), N'Семенов Григорий Олегович', N'8890 456789', 17, 1, NULL, CAST(1250.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (18, CAST(N'2025-01-18T00:00:00.000' AS DateTime), N'Тарасова Ульяна Романовна', N'1102 012345', 18, 1, N'Дети', CAST(350.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (19, CAST(N'2025-01-19T00:00:00.000' AS DateTime), N'Фролов Максим Андреевич', N'3314 568901', 19, 1, NULL, CAST(3000.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (20, CAST(N'2025-01-20T00:00:00.000' AS DateTime), N'Харитонова Алла Викторовна', N'5526 124567', 20, 2, NULL, CAST(17750.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (21, CAST(N'2025-01-21T00:00:00.000' AS DateTime), N'Цветков Артур Леонидович', N'7738 680123', 21, 1, NULL, CAST(333.33 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (22, CAST(N'2025-01-22T00:00:00.000' AS DateTime), N'Чернова Диана Сергеевна', N'9950 236789', 22, 1, N'Студент', CAST(2475.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (23, CAST(N'2025-01-23T00:00:00.000' AS DateTime), N'Шарапова Полина Юрьевна', N'1162 792345', 23, 1, N'Инвалид', CAST(787.50 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (24, CAST(N'2025-01-24T00:00:00.000' AS DateTime), N'Щербаков Роман Алексеевич', N'3374 348901', 24, 3, NULL, CAST(1125.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (25, CAST(N'2025-01-25T00:00:00.000' AS DateTime), N'Юрьева Наталья Борисовна', N'5586 904567', 25, 1, N'Ветеран', CAST(4937.50 AS Decimal(10, 2)))
GO
INSERT [dbo].[Prodazhi] ([ID_bileta], [Date_prodazhi], [FIO_passazhira], [Passport_info], [ID_reysa], [Kol_billetov], [Lgoti], [Stoimost]) VALUES (26, CAST(N'2026-11-29T00:00:00.000' AS DateTime), N'ыва', N'5586 904567', 25, 1, NULL, CAST(9875.00 AS Decimal(10, 2)))
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (1, N'Иванов', N'Алексей', N'Петрович', CAST(N'1975-04-12' AS Date), CAST(N'2000-09-01' AS Date), N'Машинист', N'М', N'ул. Ленина, 15', N'Москва', N'+79991234567')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (2, N'Сергеев', N'Александр', N'Ивановна', CAST(N'1982-07-23' AS Date), CAST(N'2005-06-15' AS Date), N'Проводник', N'Ж', N'ул. Мира, 7', N'Санкт-Петербург', N'+79162234502')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (3, N'Сидоров', N'Дмитрий', N'Николаевич', CAST(N'1979-01-05' AS Date), CAST(N'2003-03-20' AS Date), N'Транспортная безопасность', N'М', N'пр. Победы, 33', N'Москва', N'+79163234503')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (4, N'Козлова', N'Елена', N'Сергеевна', CAST(N'1990-11-17' AS Date), CAST(N'2012-08-01' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Садовая, 21', N'Казань', N'+79164234504')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (6, N'Новикова', N'Анна', N'Викторовна', CAST(N'1985-09-14' AS Date), CAST(N'2008-04-25' AS Date), N'Проводник', N'Ж', N'ул. Лесная, 44', N'Екатеринбург', N'+79166234506')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (7, N'Морозов', N'Сергей', N'Александрович', CAST(N'1972-06-08' AS Date), CAST(N'1998-07-12' AS Date), N'Машинист', N'М', N'ул. Рабочая, 56', N'Москва', N'+79167234507')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (8, N'Волкова', N'Ольга', N'Михайловна', CAST(N'1988-12-22' AS Date), CAST(N'2010-02-14' AS Date), N'Кассир-кондуктор', N'Ж', N'пр. Ленина, 12', N'Самара', N'+79168234508')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (9, N'Соколов', N'Павел', N'Дмитриевич', CAST(N'1970-08-19' AS Date), CAST(N'1997-05-30' AS Date), N'Машинист', N'М', N'ул. Советская, 3', N'Казань', N'+79169234509')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (10, N'Михайлова', N'Татьяна', N'Юрьевна', CAST(N'1983-02-27' AS Date), CAST(N'2006-09-07' AS Date), N'Проводник', N'Ж', N'ул. Школьная, 18', N'Москва', N'+79170234510')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (11, N'Федоров', N'Николай', N'Владимирович', CAST(N'1965-05-15' AS Date), CAST(N'1990-01-15' AS Date), N'Транспортная безопасность', N'М', N'пр. Мира, 29', N'Санкт-Петербург', N'+79171234511')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (12, N'Яковлева', N'Светлана', N'Олеговна', CAST(N'1993-10-04' AS Date), CAST(N'2015-11-20' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Дружбы, 5', N'Новосибирск', N'+79172234512')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (13, N'Попов', N'Андрей', N'Геннадьевич', CAST(N'1977-07-31' AS Date), CAST(N'2001-06-06' AS Date), N'Машинист', N'М', N'ул. Пушкина, 67', N'Екатеринбург', N'+79173234513')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (14, N'Лебедева', N'Наталья', N'Романовна', CAST(N'1986-04-16' AS Date), CAST(N'2009-03-01' AS Date), N'Проводник', N'Ж', N'ул. Горького, 11', N'Самара', N'+79174234514')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (15, N'Захаров', N'Виктор', N'Степанович', CAST(N'1960-11-28' AS Date), CAST(N'1985-08-15' AS Date), N'Начальник поезда', N'М', N'пр. Победы, 77', N'Москва', N'+79175234515')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (16, N'Горбунова', N'Ирина', N'Алексеевна', CAST(N'1991-03-09' AS Date), CAST(N'2013-07-10' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Чехова, 34', N'Казань', N'+79176234516')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (17, N'Кузнецов', N'Константин', N'Павлович', CAST(N'1973-09-21' AS Date), CAST(N'1999-10-25' AS Date), N'Механик', N'М', N'ул. Строителей, 9', N'Санкт-Петербург', N'+79177234517')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (18, N'Орлова', N'Валентина', N'Федоровна', CAST(N'1980-01-13' AS Date), CAST(N'2004-04-18' AS Date), N'Проводник', N'Ж', N'ул. Весенняя, 22', N'Новосибирск', N'+79178234518')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (19, N'Тихонов', N'Роман', N'Борисович', CAST(N'1976-06-25' AS Date), CAST(N'2002-12-03' AS Date), N'Транспортная безопасность', N'М', N'пр. Гагарина, 48', N'Екатеринбург', N'+79179234519')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (20, N'Зайцева', N'Людмила', N'Николаевна', CAST(N'1984-08-07' AS Date), CAST(N'2007-05-22' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Молодежная, 6', N'Самара', N'+79180234520')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (21, N'Белов', N'Евгений', N'Игоревич', CAST(N'1969-12-03' AS Date), CAST(N'1996-02-14' AS Date), N'Машинист', N'М', N'ул. Первомайская, 14', N'Москва', N'+79181234521')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (22, N'Крылова', N'Надежда', N'Вячеславовна', CAST(N'1987-05-18' AS Date), CAST(N'2011-08-30' AS Date), N'Проводник', N'Ж', N'ул. Заречная, 3', N'Казань', N'+79182234522')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (23, N'Воробьев', N'Артем', N'Леонидович', CAST(N'1995-09-02' AS Date), CAST(N'2018-01-09' AS Date), N'Механик', N'М', N'пр. Комсомольский, 25', N'Санкт-Петербург', N'+79183234523')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (24, N'Соловьева', N'Галина', N'Аркадьевна', CAST(N'1978-03-14' AS Date), CAST(N'2003-07-15' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Кленовая, 17', N'Новосибирск', N'+79184234524')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (25, N'Карпов', N'Леонид', N'Семенович', CAST(N'1963-07-29' AS Date), CAST(N'1988-06-20' AS Date), N'Начальник поезда', N'М', N'ул. Парковая, 31', N'Екатеринбург', N'+79185234525')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (26, N'цвфыв', N'фыв', N'ячсвц', CAST(N'2000-11-17' AS Date), CAST(N'2026-11-27' AS Date), N'Проводник', N'Ж', N'ыва', N'ыва', N'+76231564532')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (27, N'Лебедева', N'Алина', N'Евгеньевна', CAST(N'2002-12-03' AS Date), CAST(N'2024-11-17' AS Date), N'Начальник поезда', N'Ж', N'ул. Лесная, 148', N'Санкт-Петербург', N'+79100000001')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (28, N'Козлов', N'Иван', N'Андреевич', CAST(N'1981-05-31' AS Date), CAST(N'2001-03-17' AS Date), N'Машинист', N'М', N'ул. Садовая, 114', N'Москва', N'+79100000002')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (29, N'Лебедева', N'Елена', N'Дмитриевна', CAST(N'1985-09-02' AS Date), CAST(N'2006-05-07' AS Date), N'Машинист', N'Ж', N'ул. Победы, 116', N'Самара', N'+79100000003')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (30, N'Сидоров', N'Дмитрий', N'Борисович', CAST(N'1990-03-13' AS Date), CAST(N'2009-10-24' AS Date), N'Кассир-кондуктор', N'М', N'ул. Советская, 21', N'Самара', N'+79100000004')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (31, N'Орлова', N'Ольга', N'Дмитриевна', CAST(N'1980-06-24' AS Date), CAST(N'2022-08-26' AS Date), N'Машинист', N'Ж', N'ул. Дружбы, 109', N'Санкт-Петербург', N'+79100000005')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (32, N'Иванов', N'Максим', N'Сергеевич', CAST(N'1974-07-26' AS Date), CAST(N'2009-09-07' AS Date), N'Начальник поезда', N'М', N'ул. Пушкина, 70', N'Самара', N'+79100000006')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (33, N'Васильева', N'Елена', N'Дмитриевна', CAST(N'1960-09-24' AS Date), CAST(N'1981-12-03' AS Date), N'Машинист', N'Ж', N'ул. Чехова, 18', N'Москва', N'+79100000007')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (34, N'Морозов', N'Иван', N'Сергеевич', CAST(N'1989-08-19' AS Date), CAST(N'2011-10-30' AS Date), N'Машинист', N'М', N'ул. Дружбы, 98', N'Санкт-Петербург', N'+79100000008')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (35, N'Морозова', N'Елена', N'Борисовна', CAST(N'1966-03-16' AS Date), CAST(N'2001-02-03' AS Date), N'Начальник поезда', N'Ж', N'ул. Советская, 90', N'Екатеринбург', N'+79100000009')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (36, N'Васильев', N'Максим', N'Дмитриевич', CAST(N'1970-01-02' AS Date), CAST(N'1994-05-07' AS Date), N'Транспортная безопасность', N'М', N'ул. Лесная, 26', N'Казань', N'+79100000010')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (37, N'Лебедева', N'Дарья', N'Викторовна', CAST(N'2000-08-18' AS Date), CAST(N'2025-04-19' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Центральная, 130', N'Самара', N'+79100000011')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (38, N'Васильев', N'Александр', N'Викторович', CAST(N'1960-07-22' AS Date), CAST(N'1986-02-17' AS Date), N'Машинист', N'М', N'ул. Мира, 135', N'Казань', N'+79100000012')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (39, N'Морозова', N'Анна', N'Борисовна', CAST(N'1970-12-14' AS Date), CAST(N'2026-11-27' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Советская, 60', N'Москва', N'+79100000013')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (40, N'Смирнов', N'Дмитрий', N'Борисович', CAST(N'1989-07-07' AS Date), CAST(N'2010-04-09' AS Date), N'Проводник', N'М', N'ул. Советская, 39', N'Москва', N'+79100000014')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (41, N'Новикова', N'Алина', N'Алексеевна', CAST(N'1971-06-01' AS Date), CAST(N'2012-05-19' AS Date), N'Проводник', N'Ж', N'ул. Дружбы, 38', N'Москва', N'+79100000015')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (42, N'Смирнов', N'Иван', N'Сергеевич', CAST(N'1977-03-01' AS Date), CAST(N'2026-05-12' AS Date), N'Механик', N'М', N'ул. Мира, 106', N'Екатеринбург', N'+79100000016')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (43, N'Иванова', N'Елена', N'Борисовна', CAST(N'1980-04-16' AS Date), CAST(N'2007-12-07' AS Date), N'Проводник', N'Ж', N'ул. Пушкина, 103', N'Москва', N'+79100000017')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (44, N'Морозов', N'Артём', N'Васильевич', CAST(N'1960-11-22' AS Date), CAST(N'1983-11-13' AS Date), N'Проводник', N'М', N'ул. Мира, 5', N'Екатеринбург', N'+79100000018')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (45, N'Кузнецова', N'Дарья', N'Васильевна', CAST(N'1986-07-16' AS Date), CAST(N'2006-06-24' AS Date), N'Механик', N'Ж', N'ул. Садовая, 90', N'Новосибирск', N'+79100000019')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (46, N'Кузнецов', N'Артём', N'Андреевич', CAST(N'1962-08-25' AS Date), CAST(N'1999-12-10' AS Date), N'Механик', N'М', N'ул. Садовая, 12', N'Санкт-Петербург', N'+79100000020')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (47, N'Орлова', N'Елена', N'Дмитриевна', CAST(N'1998-05-07' AS Date), CAST(N'2019-12-15' AS Date), N'Начальник поезда', N'Ж', N'ул. Победы, 63', N'Санкт-Петербург', N'+79100000021')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (48, N'Смирнов', N'Максим', N'Сергеевич', CAST(N'1985-08-08' AS Date), CAST(N'2021-03-22' AS Date), N'Транспортная безопасность', N'М', N'ул. Садовая, 82', N'Новосибирск', N'+79100000022')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (49, N'Захарова', N'Дарья', N'Андреевна', CAST(N'1971-11-19' AS Date), CAST(N'2017-07-29' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Пушкина, 149', N'Казань', N'+79100000023')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (50, N'Захаров', N'Михаил', N'Дмитриевич', CAST(N'2001-10-31' AS Date), CAST(N'2021-02-22' AS Date), N'Машинист', N'М', N'ул. Советская, 31', N'Новосибирск', N'+79100000024')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (51, N'Лебедева', N'Ольга', N'Алексеевна', CAST(N'1995-11-27' AS Date), CAST(N'2021-05-31' AS Date), N'Начальник поезда', N'Ж', N'ул. Лесная, 142', N'Казань', N'+79100000025')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (52, N'Захаров', N'Артём', N'Васильевич', CAST(N'1990-10-12' AS Date), CAST(N'2015-08-01' AS Date), N'Проводник', N'М', N'ул. Победы, 87', N'Самара', N'+79100000026')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (53, N'Козлова', N'Екатерина', N'Евгеньевна', CAST(N'1990-09-15' AS Date), CAST(N'2014-09-02' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Центральная, 85', N'Новосибирск', N'+79100000027')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (54, N'Морозов', N'Максим', N'Евгеньевич', CAST(N'1976-05-19' AS Date), CAST(N'2025-06-16' AS Date), N'Машинист', N'М', N'ул. Центральная, 146', N'Санкт-Петербург', N'+79100000028')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (55, N'Орлова', N'Ольга', N'Ивановна', CAST(N'1993-08-20' AS Date), CAST(N'2013-08-15' AS Date), N'Начальник поезда', N'Ж', N'ул. Ленина, 122', N'Москва', N'+79100000029')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (56, N'Петров', N'Иван', N'Сергеевич', CAST(N'1968-09-27' AS Date), CAST(N'2009-01-09' AS Date), N'Кассир-кондуктор', N'М', N'ул. Советская, 121', N'Екатеринбург', N'+79100000030')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (57, N'Козлова', N'Екатерина', N'Викторовна', CAST(N'1980-02-24' AS Date), CAST(N'2020-01-04' AS Date), N'Машинист', N'Ж', N'ул. Лесная, 144', N'Санкт-Петербург', N'+79100000031')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (58, N'Иванов', N'Максим', N'Сергеевич', CAST(N'1976-08-02' AS Date), CAST(N'2001-10-16' AS Date), N'Машинист', N'М', N'ул. Лесная, 117', N'Екатеринбург', N'+79100000032')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (59, N'Петрова', N'Наталья', N'Ивановна', CAST(N'1993-02-13' AS Date), CAST(N'2013-06-27' AS Date), N'Начальник поезда', N'Ж', N'ул. Чехова, 83', N'Казань', N'+79100000033')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (60, N'Новиков', N'Кирилл', N'Сергеевич', CAST(N'1962-04-09' AS Date), CAST(N'2006-12-20' AS Date), N'Начальник поезда', N'М', N'ул. Мира, 68', N'Москва', N'+79100000034')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (61, N'Васильева', N'Мария', N'Андреевна', CAST(N'1994-01-29' AS Date), CAST(N'2024-07-20' AS Date), N'Проводник', N'Ж', N'ул. Чехова, 142', N'Самара', N'+79100000035')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (62, N'Смирнов', N'Максим', N'Борисович', CAST(N'1981-11-07' AS Date), CAST(N'2025-01-07' AS Date), N'Кассир-кондуктор', N'М', N'ул. Пушкина, 42', N'Казань', N'+79100000036')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (63, N'Лебедева', N'Дарья', N'Алексеевна', CAST(N'1978-11-07' AS Date), CAST(N'2002-04-01' AS Date), N'Машинист', N'Ж', N'ул. Победы, 83', N'Екатеринбург', N'+79100000037')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (64, N'Иванов', N'Иван', N'Андреевич', CAST(N'2000-04-16' AS Date), CAST(N'2026-02-19' AS Date), N'Механик', N'М', N'ул. Лесная, 142', N'Екатеринбург', N'+79100000038')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (65, N'Козлова', N'Дарья', N'Васильевна', CAST(N'1975-08-28' AS Date), CAST(N'2025-10-31' AS Date), N'Проводник', N'Ж', N'ул. Мира, 1', N'Санкт-Петербург', N'+79100000039')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (66, N'Новиков', N'Дмитрий', N'Евгеньевич', CAST(N'1970-01-18' AS Date), CAST(N'2005-03-12' AS Date), N'Механик', N'М', N'ул. Ленина, 16', N'Москва', N'+79100000040')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (67, N'Новикова', N'Алина', N'Васильевна', CAST(N'1971-12-10' AS Date), CAST(N'1999-03-10' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Победы, 78', N'Санкт-Петербург', N'+79100000041')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (68, N'Новиков', N'Никита', N'Викторович', CAST(N'1984-06-13' AS Date), CAST(N'2003-06-19' AS Date), N'Начальник поезда', N'М', N'ул. Победы, 96', N'Самара', N'+79100000042')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (69, N'Кузнецова', N'Анна', N'Ивановна', CAST(N'1963-04-20' AS Date), CAST(N'2016-03-02' AS Date), N'Машинист', N'Ж', N'ул. Лесная, 81', N'Санкт-Петербург', N'+79100000043')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (70, N'Петров', N'Александр', N'Дмитриевич', CAST(N'1974-11-05' AS Date), CAST(N'2002-04-21' AS Date), N'Начальник поезда', N'М', N'ул. Центральная, 61', N'Самара', N'+79100000044')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (71, N'Захарова', N'Ирина', N'Дмитриевна', CAST(N'2000-08-07' AS Date), CAST(N'2022-05-07' AS Date), N'Механик', N'Ж', N'ул. Пушкина, 131', N'Санкт-Петербург', N'+79100000045')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (72, N'Лебедев', N'Кирилл', N'Викторович', CAST(N'1978-09-20' AS Date), CAST(N'2011-01-19' AS Date), N'Проводник', N'М', N'ул. Ленина, 147', N'Екатеринбург', N'+79100000046')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (73, N'Козлова', N'Ирина', N'Алексеевна', CAST(N'1979-11-13' AS Date), CAST(N'2019-03-05' AS Date), N'Механик', N'Ж', N'ул. Пушкина, 29', N'Екатеринбург', N'+79100000047')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (74, N'Сидоров', N'Максим', N'Викторович', CAST(N'1975-09-13' AS Date), CAST(N'1994-09-02' AS Date), N'Механик', N'М', N'ул. Советская, 3', N'Санкт-Петербург', N'+79100000048')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (75, N'Васильева', N'Наталья', N'Ивановна', CAST(N'1973-06-11' AS Date), CAST(N'1996-01-14' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Чехова, 62', N'Казань', N'+79100000049')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (76, N'Смирнов', N'Иван', N'Викторович', CAST(N'1971-09-23' AS Date), CAST(N'2013-12-20' AS Date), N'Проводник', N'М', N'ул. Дружбы, 130', N'Новосибирск', N'+79100000050')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (77, N'Сидорова', N'Елена', N'Викторовна', CAST(N'1992-11-12' AS Date), CAST(N'2018-02-19' AS Date), N'Машинист', N'Ж', N'ул. Победы, 91', N'Казань', N'+79100000051')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (78, N'Орлов', N'Михаил', N'Алексеевич', CAST(N'1960-02-24' AS Date), CAST(N'2011-07-12' AS Date), N'Транспортная безопасность', N'М', N'ул. Пушкина, 137', N'Москва', N'+79100000052')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (79, N'Орлова', N'Елена', N'Алексеевна', CAST(N'1993-10-12' AS Date), CAST(N'2013-03-15' AS Date), N'Механик', N'Ж', N'ул. Дружбы, 104', N'Москва', N'+79100000053')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (80, N'Смирнов', N'Кирилл', N'Сергеевич', CAST(N'1983-01-03' AS Date), CAST(N'2023-11-07' AS Date), N'Начальник поезда', N'М', N'ул. Лесная, 107', N'Казань', N'+79100000054')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (81, N'Кузнецова', N'Мария', N'Васильевна', CAST(N'1984-11-18' AS Date), CAST(N'2017-12-28' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Советская, 112', N'Санкт-Петербург', N'+79100000055')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (82, N'Сидоров', N'Роман', N'Алексеевич', CAST(N'1973-04-02' AS Date), CAST(N'2001-06-04' AS Date), N'Машинист', N'М', N'ул. Советская, 139', N'Екатеринбург', N'+79100000056')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (83, N'Лебедева', N'Алина', N'Евгеньевна', CAST(N'1960-08-24' AS Date), CAST(N'1996-12-22' AS Date), N'Механик', N'Ж', N'ул. Центральная, 35', N'Казань', N'+79100000057')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (84, N'Иванов', N'Александр', N'Александрович', CAST(N'1993-04-10' AS Date), CAST(N'2019-05-14' AS Date), N'Кассир-кондуктор', N'М', N'ул. Мира, 146', N'Самара', N'+79100000058')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (85, N'Орлова', N'Ольга', N'Александровна', CAST(N'1974-01-11' AS Date), CAST(N'2009-11-11' AS Date), N'Машинист', N'Ж', N'ул. Чехова, 100', N'Санкт-Петербург', N'+79100000059')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (86, N'Захаров', N'Артём', N'Викторович', CAST(N'1987-08-14' AS Date), CAST(N'2011-02-23' AS Date), N'Транспортная безопасность', N'М', N'ул. Лесная, 67', N'Казань', N'+79100000060')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (87, N'Морозова', N'София', N'Борисовна', CAST(N'1994-05-03' AS Date), CAST(N'2015-01-09' AS Date), N'Механик', N'Ж', N'ул. Дружбы, 121', N'Казань', N'+79100000061')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (88, N'Козлов', N'Роман', N'Андреевич', CAST(N'1974-10-08' AS Date), CAST(N'2024-01-07' AS Date), N'Проводник', N'М', N'ул. Ленина, 3', N'Новосибирск', N'+79100000062')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (89, N'Васильева', N'Мария', N'Викторовна', CAST(N'1980-03-18' AS Date), CAST(N'2021-07-13' AS Date), N'Машинист', N'Ж', N'ул. Дружбы, 37', N'Самара', N'+79100000063')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (90, N'Морозов', N'Артём', N'Борисович', CAST(N'1990-11-07' AS Date), CAST(N'2022-08-15' AS Date), N'Машинист', N'М', N'ул. Садовая, 115', N'Казань', N'+79100000064')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (91, N'Козлова', N'Ирина', N'Сергеевна', CAST(N'1969-06-30' AS Date), CAST(N'2020-02-01' AS Date), N'Механик', N'Ж', N'ул. Мира, 83', N'Казань', N'+79100000065')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (92, N'Кузнецов', N'Артём', N'Андреевич', CAST(N'1986-07-26' AS Date), CAST(N'2024-02-08' AS Date), N'Кассир-кондуктор', N'М', N'ул. Ленина, 119', N'Новосибирск', N'+79100000066')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (93, N'Захарова', N'София', N'Васильевна', CAST(N'1967-01-25' AS Date), CAST(N'2016-05-20' AS Date), N'Машинист', N'Ж', N'ул. Мира, 10', N'Москва', N'+79100000067')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (94, N'Лебедев', N'Иван', N'Андреевич', CAST(N'1986-09-14' AS Date), CAST(N'2022-03-02' AS Date), N'Кассир-кондуктор', N'М', N'ул. Центральная, 3', N'Новосибирск', N'+79100000068')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (95, N'Васильева', N'Алина', N'Александровна', CAST(N'1996-01-02' AS Date), CAST(N'2021-05-24' AS Date), N'Начальник поезда', N'Ж', N'ул. Ленина, 103', N'Новосибирск', N'+79100000069')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (96, N'Лебедев', N'Александр', N'Дмитриевич', CAST(N'1998-11-01' AS Date), CAST(N'2018-07-07' AS Date), N'Проводник', N'М', N'ул. Мира, 34', N'Новосибирск', N'+79100000070')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (97, N'Козлова', N'Алина', N'Андреевна', CAST(N'1981-09-29' AS Date), CAST(N'2010-07-07' AS Date), N'Механик', N'Ж', N'ул. Садовая, 50', N'Санкт-Петербург', N'+79100000071')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (98, N'Морозов', N'Александр', N'Андреевич', CAST(N'1968-08-21' AS Date), CAST(N'2026-08-30' AS Date), N'Машинист', N'М', N'ул. Центральная, 44', N'Новосибирск', N'+79100000072')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (99, N'Смирнова', N'Ольга', N'Ивановна', CAST(N'1967-06-15' AS Date), CAST(N'1994-07-16' AS Date), N'Проводник', N'Ж', N'ул. Ленина, 77', N'Новосибирск', N'+79100000073')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (100, N'Новиков', N'Никита', N'Иванович', CAST(N'1999-07-19' AS Date), CAST(N'2021-12-20' AS Date), N'Начальник поезда', N'М', N'ул. Чехова, 8', N'Екатеринбург', N'+79100000074')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (101, N'Козлова', N'Ольга', N'Борисовна', CAST(N'1988-08-06' AS Date), CAST(N'2015-05-03' AS Date), N'Механик', N'Ж', N'ул. Чехова, 127', N'Екатеринбург', N'+79100000075')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (102, N'Сидоров', N'Егор', N'Александрович', CAST(N'1985-11-04' AS Date), CAST(N'2025-07-06' AS Date), N'Транспортная безопасность', N'М', N'ул. Центральная, 83', N'Казань', N'+79100000076')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (103, N'Васильева', N'Мария', N'Борисовна', CAST(N'1963-02-14' AS Date), CAST(N'1984-07-06' AS Date), N'Начальник поезда', N'Ж', N'ул. Садовая, 39', N'Казань', N'+79100000077')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (104, N'Смирнов', N'Егор', N'Алексеевич', CAST(N'1990-03-22' AS Date), CAST(N'2020-12-11' AS Date), N'Механик', N'М', N'ул. Победы, 10', N'Самара', N'+79100000078')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (105, N'Козлова', N'Екатерина', N'Ивановна', CAST(N'1974-07-04' AS Date), CAST(N'2023-07-31' AS Date), N'Проводник', N'Ж', N'ул. Мира, 145', N'Казань', N'+79100000079')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (106, N'Иванов', N'Егор', N'Сергеевич', CAST(N'1998-11-18' AS Date), CAST(N'2025-01-10' AS Date), N'Начальник поезда', N'М', N'ул. Мира, 102', N'Казань', N'+79100000080')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (107, N'Лебедева', N'София', N'Борисовна', CAST(N'2004-01-31' AS Date), CAST(N'2022-10-18' AS Date), N'Машинист', N'Ж', N'ул. Лесная, 33', N'Новосибирск', N'+79100000081')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (108, N'Орлов', N'Дмитрий', N'Андреевич', CAST(N'1987-10-04' AS Date), CAST(N'2009-12-25' AS Date), N'Кассир-кондуктор', N'М', N'ул. Садовая, 75', N'Екатеринбург', N'+79100000082')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (109, N'Смирнова', N'Екатерина', N'Дмитриевна', CAST(N'1983-02-04' AS Date), CAST(N'2022-07-08' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Садовая, 27', N'Новосибирск', N'+79100000083')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (110, N'Козлов', N'Артём', N'Дмитриевич', CAST(N'1990-09-19' AS Date), CAST(N'2026-06-19' AS Date), N'Проводник', N'М', N'ул. Лесная, 73', N'Санкт-Петербург', N'+79100000084')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (111, N'Орлова', N'София', N'Викторовна', CAST(N'1960-12-13' AS Date), CAST(N'2006-03-01' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Мира, 29', N'Екатеринбург', N'+79100000085')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (112, N'Лебедев', N'Максим', N'Викторович', CAST(N'1985-02-24' AS Date), CAST(N'2006-01-09' AS Date), N'Транспортная безопасность', N'М', N'ул. Победы, 80', N'Москва', N'+79100000086')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (113, N'Кузнецова', N'Анна', N'Васильевна', CAST(N'1962-06-26' AS Date), CAST(N'2023-01-16' AS Date), N'Начальник поезда', N'Ж', N'ул. Садовая, 74', N'Москва', N'+79100000087')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (114, N'Орлов', N'Дмитрий', N'Евгеньевич', CAST(N'1979-06-03' AS Date), CAST(N'2004-10-25' AS Date), N'Проводник', N'М', N'ул. Центральная, 27', N'Екатеринбург', N'+79100000088')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (115, N'Кузнецова', N'Анна', N'Евгеньевна', CAST(N'1993-10-08' AS Date), CAST(N'2018-10-29' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Лесная, 80', N'Екатеринбург', N'+79100000089')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (116, N'Смирнов', N'Артём', N'Иванович', CAST(N'1986-11-12' AS Date), CAST(N'2009-05-05' AS Date), N'Машинист', N'М', N'ул. Победы, 108', N'Санкт-Петербург', N'+79100000090')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (117, N'Петрова', N'Дарья', N'Ивановна', CAST(N'1961-10-29' AS Date), CAST(N'2012-04-29' AS Date), N'Механик', N'Ж', N'ул. Лесная, 79', N'Новосибирск', N'+79100000091')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (118, N'Васильев', N'Егор', N'Васильевич', CAST(N'1983-02-09' AS Date), CAST(N'2004-05-08' AS Date), N'Машинист', N'М', N'ул. Лесная, 101', N'Казань', N'+79100000092')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (119, N'Морозова', N'Наталья', N'Дмитриевна', CAST(N'1986-08-15' AS Date), CAST(N'2023-08-30' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Ленина, 125', N'Санкт-Петербург', N'+79100000093')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (120, N'Иванов', N'Александр', N'Борисович', CAST(N'1998-05-29' AS Date), CAST(N'2023-09-05' AS Date), N'Машинист', N'М', N'ул. Чехова, 7', N'Новосибирск', N'+79100000094')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (121, N'Морозова', N'Ирина', N'Сергеевна', CAST(N'1966-08-02' AS Date), CAST(N'2001-05-15' AS Date), N'Проводник', N'Ж', N'ул. Ленина, 50', N'Новосибирск', N'+79100000095')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (122, N'Петров', N'Егор', N'Дмитриевич', CAST(N'2001-09-11' AS Date), CAST(N'2022-12-15' AS Date), N'Начальник поезда', N'М', N'ул. Чехова, 143', N'Казань', N'+79100000096')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (123, N'Орлова', N'Екатерина', N'Евгеньевна', CAST(N'1974-12-19' AS Date), CAST(N'2025-06-09' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Чехова, 68', N'Екатеринбург', N'+79100000097')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (124, N'Петров', N'Михаил', N'Евгеньевич', CAST(N'1983-08-15' AS Date), CAST(N'2004-11-16' AS Date), N'Начальник поезда', N'М', N'ул. Садовая, 63', N'Самара', N'+79100000098')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (125, N'Лебедева', N'Елена', N'Дмитриевна', CAST(N'1998-07-07' AS Date), CAST(N'2024-06-01' AS Date), N'Начальник поезда', N'Ж', N'ул. Чехова, 86', N'Казань', N'+79100000099')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (126, N'Новиков', N'Михаил', N'Иванович', CAST(N'1986-11-25' AS Date), CAST(N'2013-09-23' AS Date), N'Проводник', N'М', N'ул. Чехова, 103', N'Новосибирск', N'+79100000100')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (127, N'Петрова', N'София', N'Борисовна', CAST(N'1989-09-21' AS Date), CAST(N'2020-11-24' AS Date), N'Машинист', N'Ж', N'ул. Пушкина, 17', N'Москва', N'+79100000101')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (128, N'Орлов', N'Михаил', N'Борисович', CAST(N'1987-04-02' AS Date), CAST(N'2026-03-10' AS Date), N'Машинист', N'М', N'ул. Чехова, 48', N'Самара', N'+79100000102')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (129, N'Сидорова', N'София', N'Борисовна', CAST(N'1999-11-12' AS Date), CAST(N'2019-12-16' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Мира, 139', N'Казань', N'+79100000103')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (130, N'Лебедев', N'Егор', N'Дмитриевич', CAST(N'1987-01-04' AS Date), CAST(N'2010-10-05' AS Date), N'Начальник поезда', N'М', N'ул. Пушкина, 94', N'Новосибирск', N'+79100000104')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (131, N'Сидорова', N'Екатерина', N'Дмитриевна', CAST(N'1993-03-01' AS Date), CAST(N'2026-08-05' AS Date), N'Начальник поезда', N'Ж', N'ул. Победы, 37', N'Самара', N'+79100000105')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (132, N'Сидоров', N'Иван', N'Иванович', CAST(N'1966-07-30' AS Date), CAST(N'2022-04-12' AS Date), N'Машинист', N'М', N'ул. Центральная, 74', N'Казань', N'+79100000106')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (133, N'Новикова', N'София', N'Дмитриевна', CAST(N'1962-09-30' AS Date), CAST(N'1991-01-31' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Чехова, 37', N'Самара', N'+79100000107')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (134, N'Сидоров', N'Иван', N'Иванович', CAST(N'1999-10-31' AS Date), CAST(N'2024-06-03' AS Date), N'Проводник', N'М', N'ул. Лесная, 93', N'Санкт-Петербург', N'+79100000108')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (135, N'Кузнецова', N'Мария', N'Ивановна', CAST(N'1990-03-11' AS Date), CAST(N'2026-07-16' AS Date), N'Машинист', N'Ж', N'ул. Лесная, 53', N'Екатеринбург', N'+79100000109')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (136, N'Васильев', N'Артём', N'Иванович', CAST(N'1998-04-21' AS Date), CAST(N'2019-05-14' AS Date), N'Транспортная безопасность', N'М', N'ул. Лесная, 109', N'Самара', N'+79100000110')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (137, N'Иванова', N'Ирина', N'Ивановна', CAST(N'1965-01-15' AS Date), CAST(N'2024-03-01' AS Date), N'Проводник', N'Ж', N'ул. Ленина, 57', N'Казань', N'+79100000111')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (138, N'Васильев', N'Артём', N'Евгеньевич', CAST(N'1982-10-12' AS Date), CAST(N'2009-08-01' AS Date), N'Транспортная безопасность', N'М', N'ул. Пушкина, 51', N'Санкт-Петербург', N'+79100000112')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (139, N'Васильева', N'Алина', N'Викторовна', CAST(N'1980-01-08' AS Date), CAST(N'2000-06-22' AS Date), N'Механик', N'Ж', N'ул. Ленина, 56', N'Санкт-Петербург', N'+79100000113')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (140, N'Морозов', N'Дмитрий', N'Евгеньевич', CAST(N'1979-10-03' AS Date), CAST(N'2008-09-09' AS Date), N'Механик', N'М', N'ул. Дружбы, 116', N'Санкт-Петербург', N'+79100000114')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (141, N'Иванова', N'Елена', N'Алексеевна', CAST(N'1963-03-04' AS Date), CAST(N'1993-08-14' AS Date), N'Проводник', N'Ж', N'ул. Мира, 11', N'Екатеринбург', N'+79100000115')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (142, N'Иванов', N'Артём', N'Алексеевич', CAST(N'1974-01-26' AS Date), CAST(N'2021-06-27' AS Date), N'Начальник поезда', N'М', N'ул. Советская, 91', N'Казань', N'+79100000116')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (143, N'Новикова', N'Анна', N'Викторовна', CAST(N'1997-12-06' AS Date), CAST(N'2022-04-20' AS Date), N'Механик', N'Ж', N'ул. Победы, 78', N'Казань', N'+79100000117')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (144, N'Лебедев', N'Александр', N'Викторович', CAST(N'1988-01-05' AS Date), CAST(N'2010-02-26' AS Date), N'Кассир-кондуктор', N'М', N'ул. Советская, 77', N'Новосибирск', N'+79100000118')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (145, N'Кузнецова', N'Ирина', N'Алексеевна', CAST(N'1961-02-03' AS Date), CAST(N'2013-10-14' AS Date), N'Начальник поезда', N'Ж', N'ул. Садовая, 149', N'Екатеринбург', N'+79100000119')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (146, N'Петров', N'Артём', N'Евгеньевич', CAST(N'1981-05-10' AS Date), CAST(N'2023-12-19' AS Date), N'Начальник поезда', N'М', N'ул. Ленина, 62', N'Самара', N'+79100000120')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (147, N'Иванова', N'Мария', N'Викторовна', CAST(N'1964-03-15' AS Date), CAST(N'2021-10-22' AS Date), N'Проводник', N'Ж', N'ул. Пушкина, 100', N'Казань', N'+79991234568')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (148, N'Сидоров', N'Иван', N'Алексеевич', CAST(N'1960-02-21' AS Date), CAST(N'2005-12-18' AS Date), N'Проводник', N'М', N'ул. Советская, 46', N'Самара', N'+79991234569')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (149, N'Петрова', N'София', N'Борисовна', CAST(N'2002-04-13' AS Date), CAST(N'2026-01-29' AS Date), N'Проводник', N'Ж', N'ул. Советская, 72', N'Екатеринбург', N'+79991234570')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (150, N'Васильев', N'Кирилл', N'Сергеевич', CAST(N'2004-12-25' AS Date), CAST(N'2023-07-05' AS Date), N'Проводник', N'М', N'ул. Лесная, 3', N'Казань', N'+79991234571')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (151, N'Морозова', N'Дарья', N'Алексеевна', CAST(N'1961-09-02' AS Date), CAST(N'2000-03-07' AS Date), N'Проводник', N'Ж', N'ул. Садовая, 145', N'Новосибирск', N'+79991234572')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (152, N'Васильев', N'Егор', N'Сергеевич', CAST(N'1976-04-02' AS Date), CAST(N'2018-01-10' AS Date), N'Проводник', N'М', N'ул. Центральная, 143', N'Санкт-Петербург', N'+79991234573')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (153, N'Новикова', N'София', N'Ивановна', CAST(N'1994-02-15' AS Date), CAST(N'2025-07-20' AS Date), N'Проводник', N'Ж', N'ул. Садовая, 79', N'Екатеринбург', N'+79991234574')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (154, N'Сидоров', N'Никита', N'Алексеевич', CAST(N'1999-08-28' AS Date), CAST(N'2022-12-06' AS Date), N'Проводник', N'М', N'ул. Ленина, 36', N'Москва', N'+79991234575')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (155, N'Захарова', N'Елена', N'Викторовна', CAST(N'2000-08-04' AS Date), CAST(N'2021-10-17' AS Date), N'Проводник', N'Ж', N'ул. Победы, 143', N'Москва', N'+79991234576')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (156, N'Козлов', N'Никита', N'Сергеевич', CAST(N'1999-07-03' AS Date), CAST(N'2021-01-04' AS Date), N'Проводник', N'М', N'ул. Садовая, 107', N'Самара', N'+79991234577')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (157, N'Кузнецова', N'Екатерина', N'Ивановна', CAST(N'1972-05-13' AS Date), CAST(N'1990-12-22' AS Date), N'Проводник', N'Ж', N'ул. Лесная, 65', N'Москва', N'+79991234578')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (158, N'Петров', N'Максим', N'Иванович', CAST(N'2001-05-04' AS Date), CAST(N'2026-08-25' AS Date), N'Проводник', N'М', N'ул. Мира, 80', N'Екатеринбург', N'+79991234579')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (159, N'Новикова', N'Наталья', N'Александровна', CAST(N'1970-01-07' AS Date), CAST(N'1996-04-08' AS Date), N'Проводник', N'Ж', N'ул. Ленина, 11', N'Москва', N'+79991234580')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (160, N'Васильев', N'Дмитрий', N'Евгеньевич', CAST(N'1995-08-02' AS Date), CAST(N'2022-12-27' AS Date), N'Проводник', N'М', N'ул. Дружбы, 98', N'Новосибирск', N'+79991234581')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (161, N'Новикова', N'Ирина', N'Борисовна', CAST(N'2000-09-09' AS Date), CAST(N'2025-07-24' AS Date), N'Проводник', N'Ж', N'ул. Центральная, 9', N'Москва', N'+79991234582')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (162, N'Новиков', N'Максим', N'Васильевич', CAST(N'1992-09-17' AS Date), CAST(N'2019-05-26' AS Date), N'Проводник', N'М', N'ул. Ленина, 62', N'Казань', N'+79991234583')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (163, N'Орлова', N'Алина', N'Васильевна', CAST(N'1999-10-05' AS Date), CAST(N'2022-05-30' AS Date), N'Проводник', N'Ж', N'ул. Победы, 134', N'Казань', N'+79991234584')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (164, N'Орлов', N'Дмитрий', N'Иванович', CAST(N'1982-05-23' AS Date), CAST(N'2017-12-07' AS Date), N'Проводник', N'М', N'ул. Садовая, 26', N'Казань', N'+79991234585')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (165, N'Сидорова', N'Алина', N'Борисовна', CAST(N'1996-08-28' AS Date), CAST(N'2015-10-03' AS Date), N'Проводник', N'Ж', N'ул. Победы, 150', N'Москва', N'+79991234586')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (166, N'Лебедев', N'Никита', N'Иванович', CAST(N'1979-12-20' AS Date), CAST(N'2022-04-16' AS Date), N'Проводник', N'М', N'ул. Ленина, 68', N'Казань', N'+79991234587')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (167, N'Кузнецова', N'Ольга', N'Дмитриевна', CAST(N'1968-11-06' AS Date), CAST(N'2019-12-02' AS Date), N'Проводник', N'Ж', N'ул. Центральная, 75', N'Казань', N'+79991234588')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (168, N'Иванов', N'Кирилл', N'Викторович', CAST(N'1996-02-04' AS Date), CAST(N'2022-08-14' AS Date), N'Проводник', N'М', N'ул. Центральная, 47', N'Самара', N'+79991234589')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (169, N'Козлова', N'Анна', N'Алексеевна', CAST(N'1994-09-15' AS Date), CAST(N'2022-10-13' AS Date), N'Проводник', N'Ж', N'ул. Лесная, 142', N'Казань', N'+79991234590')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (170, N'Козлов', N'Дмитрий', N'Иванович', CAST(N'2004-12-27' AS Date), CAST(N'2024-04-21' AS Date), N'Проводник', N'М', N'ул. Ленина, 92', N'Казань', N'+79991234591')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (171, N'Новикова', N'Мария', N'Сергеевна', CAST(N'1983-07-05' AS Date), CAST(N'2005-08-13' AS Date), N'Проводник', N'Ж', N'ул. Ленина, 114', N'Новосибирск', N'+79991234592')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (172, N'Морозов', N'Никита', N'Сергеевич', CAST(N'1987-12-29' AS Date), CAST(N'2016-11-21' AS Date), N'Проводник', N'М', N'ул. Садовая, 46', N'Новосибирск', N'+79991234593')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (173, N'Иванова', N'Елена', N'Викторовна', CAST(N'1994-02-11' AS Date), CAST(N'2024-04-07' AS Date), N'Проводник', N'Ж', N'ул. Лесная, 43', N'Москва', N'+79991234594')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (174, N'Козлов', N'Артём', N'Викторович', CAST(N'1963-10-22' AS Date), CAST(N'2018-12-21' AS Date), N'Проводник', N'М', N'ул. Мира, 102', N'Екатеринбург', N'+79991234595')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (175, N'Смирнова', N'Мария', N'Викторовна', CAST(N'1968-06-02' AS Date), CAST(N'2008-11-20' AS Date), N'Проводник', N'Ж', N'ул. Дружбы, 105', N'Екатеринбург', N'+79991234596')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (176, N'Захаров', N'Александр', N'Васильевич', CAST(N'1971-11-13' AS Date), CAST(N'1994-08-29' AS Date), N'Проводник', N'М', N'ул. Лесная, 6', N'Москва', N'+79991234597')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (177, N'Орлова', N'София', N'Сергеевна', CAST(N'1960-12-30' AS Date), CAST(N'2016-02-08' AS Date), N'Проводник', N'Ж', N'ул. Лесная, 74', N'Санкт-Петербург', N'+79991234598')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (178, N'Захаров', N'Дмитрий', N'Сергеевич', CAST(N'1977-05-07' AS Date), CAST(N'2021-10-13' AS Date), N'Проводник', N'М', N'ул. Мира, 119', N'Екатеринбург', N'+79991234599')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (179, N'Кузнецова', N'Дарья', N'Сергеевна', CAST(N'1964-06-19' AS Date), CAST(N'1985-11-08' AS Date), N'Проводник', N'Ж', N'ул. Мира, 82', N'Казань', N'+79991234600')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (180, N'Лебедев', N'Дмитрий', N'Васильевич', CAST(N'1967-05-14' AS Date), CAST(N'2018-05-06' AS Date), N'Проводник', N'М', N'ул. Лесная, 41', N'Новосибирск', N'+79991234601')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (181, N'Петрова', N'Ирина', N'Андреевна', CAST(N'1992-07-30' AS Date), CAST(N'2021-04-29' AS Date), N'Проводник', N'Ж', N'ул. Мира, 137', N'Новосибирск', N'+79991234602')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (182, N'Морозов', N'Кирилл', N'Александрович', CAST(N'1978-09-08' AS Date), CAST(N'1999-08-10' AS Date), N'Проводник', N'М', N'ул. Победы, 59', N'Новосибирск', N'+79991234603')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (183, N'Козлова', N'Ольга', N'Андреевна', CAST(N'1990-10-06' AS Date), CAST(N'2017-08-24' AS Date), N'Проводник', N'Ж', N'ул. Лесная, 115', N'Санкт-Петербург', N'+79991234604')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (184, N'Сидоров', N'Иван', N'Иванович', CAST(N'1996-08-16' AS Date), CAST(N'2026-04-30' AS Date), N'Проводник', N'М', N'ул. Центральная, 13', N'Новосибирск', N'+79991234605')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (185, N'Смирнова', N'Ольга', N'Васильевна', CAST(N'1973-01-12' AS Date), CAST(N'2020-05-13' AS Date), N'Проводник', N'Ж', N'ул. Чехова, 125', N'Новосибирск', N'+79991234606')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (186, N'Козлов', N'Егор', N'Викторович', CAST(N'1973-11-21' AS Date), CAST(N'2022-04-10' AS Date), N'Проводник', N'М', N'ул. Пушкина, 130', N'Санкт-Петербург', N'+79991234607')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (187, N'Морозова', N'Алина', N'Борисовна', CAST(N'1977-06-26' AS Date), CAST(N'2015-07-05' AS Date), N'Проводник', N'Ж', N'ул. Ленина, 111', N'Екатеринбург', N'+79991234608')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (188, N'Козлов', N'Егор', N'Андреевич', CAST(N'1984-10-02' AS Date), CAST(N'2008-07-26' AS Date), N'Проводник', N'М', N'ул. Лесная, 145', N'Казань', N'+79991234609')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (189, N'Иванова', N'Елена', N'Сергеевна', CAST(N'1976-03-17' AS Date), CAST(N'2020-01-16' AS Date), N'Проводник', N'Ж', N'ул. Мира, 114', N'Санкт-Петербург', N'+79991234610')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (190, N'Смирнов', N'Роман', N'Борисович', CAST(N'1992-01-30' AS Date), CAST(N'2017-05-06' AS Date), N'Проводник', N'М', N'ул. Чехова, 113', N'Санкт-Петербург', N'+79991234611')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (191, N'Иванова', N'Дарья', N'Борисовна', CAST(N'1960-05-05' AS Date), CAST(N'1981-02-01' AS Date), N'Проводник', N'Ж', N'ул. Победы, 20', N'Санкт-Петербург', N'+79991234612')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (192, N'Сидоров', N'Роман', N'Васильевич', CAST(N'1999-02-28' AS Date), CAST(N'2024-09-08' AS Date), N'Проводник', N'М', N'ул. Лесная, 11', N'Казань', N'+79991234613')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (193, N'Васильева', N'София', N'Викторовна', CAST(N'1962-03-06' AS Date), CAST(N'2000-01-03' AS Date), N'Проводник', N'Ж', N'ул. Дружбы, 54', N'Новосибирск', N'+79991234614')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (194, N'Новиков', N'Дмитрий', N'Евгеньевич', CAST(N'2003-09-30' AS Date), CAST(N'2022-07-18' AS Date), N'Проводник', N'М', N'ул. Садовая, 100', N'Санкт-Петербург', N'+79991234615')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (195, N'Захарова', N'Ольга', N'Евгеньевна', CAST(N'1970-06-22' AS Date), CAST(N'2025-04-16' AS Date), N'Проводник', N'Ж', N'ул. Садовая, 115', N'Казань', N'+79991234616')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (196, N'Сидоров', N'Александр', N'Викторович', CAST(N'1972-05-27' AS Date), CAST(N'2024-06-12' AS Date), N'Проводник', N'М', N'ул. Дружбы, 113', N'Екатеринбург', N'+79991234617')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (197, N'Новикова', N'Екатерина', N'Евгеньевна', CAST(N'1967-12-14' AS Date), CAST(N'1999-05-31' AS Date), N'Проводник', N'Ж', N'ул. Победы, 22', N'Новосибирск', N'+79991234618')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (198, N'Сидоров', N'Кирилл', N'Дмитриевич', CAST(N'1989-08-28' AS Date), CAST(N'2015-05-28' AS Date), N'Проводник', N'М', N'ул. Чехова, 99', N'Санкт-Петербург', N'+79991234619')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (199, N'Козлова', N'София', N'Ивановна', CAST(N'1979-03-10' AS Date), CAST(N'2024-11-20' AS Date), N'Проводник', N'Ж', N'ул. Чехова, 132', N'Самара', N'+79991234620')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (200, N'Орлов', N'Артём', N'Андреевич', CAST(N'1996-07-17' AS Date), CAST(N'2018-08-17' AS Date), N'Проводник', N'М', N'ул. Лесная, 115', N'Санкт-Петербург', N'+79991234621')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (201, N'Кузнецова', N'Наталья', N'Борисовна', CAST(N'1967-05-04' AS Date), CAST(N'2025-09-28' AS Date), N'Проводник', N'Ж', N'ул. Лесная, 78', N'Москва', N'+79991234622')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (202, N'Петров', N'Дмитрий', N'Иванович', CAST(N'1965-12-14' AS Date), CAST(N'2019-01-14' AS Date), N'Проводник', N'М', N'ул. Дружбы, 132', N'Санкт-Петербург', N'+79991234623')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (203, N'Смирнова', N'Наталья', N'Александровна', CAST(N'1975-03-17' AS Date), CAST(N'2002-02-21' AS Date), N'Проводник', N'Ж', N'ул. Советская, 133', N'Екатеринбург', N'+79991234624')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (204, N'Лебедев', N'Роман', N'Борисович', CAST(N'1971-07-26' AS Date), CAST(N'2023-01-04' AS Date), N'Проводник', N'М', N'ул. Чехова, 121', N'Москва', N'+79991234625')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (205, N'Сидорова', N'Наталья', N'Васильевна', CAST(N'1977-10-22' AS Date), CAST(N'2017-05-18' AS Date), N'Проводник', N'Ж', N'ул. Садовая, 17', N'Санкт-Петербург', N'+79991234626')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (206, N'Васильев', N'Никита', N'Александрович', CAST(N'1980-09-29' AS Date), CAST(N'2003-08-30' AS Date), N'Проводник', N'М', N'ул. Победы, 92', N'Самара', N'+79991234627')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (207, N'Кузнецова', N'София', N'Дмитриевна', CAST(N'2004-11-10' AS Date), CAST(N'2024-07-30' AS Date), N'Проводник', N'Ж', N'ул. Центральная, 67', N'Казань', N'+79991234628')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (208, N'Лебедев', N'Артём', N'Андреевич', CAST(N'1969-03-20' AS Date), CAST(N'2008-09-13' AS Date), N'Проводник', N'М', N'ул. Дружбы, 46', N'Москва', N'+79991234629')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (209, N'Васильева', N'Алина', N'Борисовна', CAST(N'2001-06-22' AS Date), CAST(N'2024-12-23' AS Date), N'Проводник', N'Ж', N'ул. Советская, 94', N'Самара', N'+79991234630')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (210, N'Захаров', N'Егор', N'Алексеевич', CAST(N'1975-04-21' AS Date), CAST(N'2010-03-08' AS Date), N'Проводник', N'М', N'ул. Пушкина, 94', N'Казань', N'+79991234631')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (211, N'Сидорова', N'Ирина', N'Александровна', CAST(N'1997-03-14' AS Date), CAST(N'2022-05-13' AS Date), N'Проводник', N'Ж', N'ул. Победы, 71', N'Казань', N'+79991234632')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (212, N'Сидоров', N'Егор', N'Евгеньевич', CAST(N'1989-10-14' AS Date), CAST(N'2022-01-14' AS Date), N'Проводник', N'М', N'ул. Ленина, 92', N'Москва', N'+79991234633')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (213, N'Смирнова', N'Дарья', N'Андреевна', CAST(N'1998-11-04' AS Date), CAST(N'2025-02-28' AS Date), N'Проводник', N'Ж', N'ул. Ленина, 85', N'Москва', N'+79991234634')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (214, N'Новиков', N'Егор', N'Иванович', CAST(N'1992-12-12' AS Date), CAST(N'2014-01-29' AS Date), N'Проводник', N'М', N'ул. Дружбы, 115', N'Новосибирск', N'+79991234635')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (215, N'Васильева', N'Мария', N'Дмитриевна', CAST(N'1981-02-11' AS Date), CAST(N'2017-12-07' AS Date), N'Проводник', N'Ж', N'ул. Дружбы, 45', N'Новосибирск', N'+79991234636')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (216, N'Лебедев', N'Роман', N'Андреевич', CAST(N'1992-11-10' AS Date), CAST(N'2023-08-30' AS Date), N'Проводник', N'М', N'ул. Мира, 46', N'Самара', N'+79991234637')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (217, N'Сидорова', N'Анна', N'Алексеевна', CAST(N'1987-12-24' AS Date), CAST(N'2013-03-12' AS Date), N'Проводник', N'Ж', N'ул. Ленина, 134', N'Москва', N'+79991234638')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (218, N'Иванов', N'Артём', N'Викторович', CAST(N'2003-04-05' AS Date), CAST(N'2023-05-25' AS Date), N'Проводник', N'М', N'ул. Лесная, 48', N'Москва', N'+79991234639')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (219, N'Новикова', N'Ирина', N'Андреевна', CAST(N'1965-06-03' AS Date), CAST(N'1983-07-24' AS Date), N'Проводник', N'Ж', N'ул. Центральная, 3', N'Москва', N'+79991234640')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (220, N'Петров', N'Никита', N'Викторович', CAST(N'2000-12-12' AS Date), CAST(N'2020-02-21' AS Date), N'Проводник', N'М', N'ул. Центральная, 139', N'Санкт-Петербург', N'+79991234641')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (221, N'Смирнова', N'Елена', N'Викторовна', CAST(N'1991-11-29' AS Date), CAST(N'2025-06-17' AS Date), N'Проводник', N'Ж', N'ул. Ленина, 99', N'Москва', N'+79991234642')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (222, N'Лебедев', N'Кирилл', N'Борисович', CAST(N'1971-11-27' AS Date), CAST(N'1995-09-15' AS Date), N'Проводник', N'М', N'ул. Советская, 69', N'Москва', N'+79991234643')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (223, N'Морозова', N'Алина', N'Евгеньевна', CAST(N'1976-12-29' AS Date), CAST(N'2006-01-14' AS Date), N'Проводник', N'Ж', N'ул. Центральная, 116', N'Самара', N'+79991234644')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (224, N'Петров', N'Дмитрий', N'Васильевич', CAST(N'1962-07-25' AS Date), CAST(N'2014-11-28' AS Date), N'Проводник', N'М', N'ул. Центральная, 149', N'Москва', N'+79991234645')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (225, N'Сидорова', N'Наталья', N'Викторовна', CAST(N'1986-11-30' AS Date), CAST(N'2005-05-13' AS Date), N'Проводник', N'Ж', N'ул. Дружбы, 99', N'Казань', N'+79991234646')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (226, N'Козлов', N'Максим', N'Васильевич', CAST(N'1974-08-16' AS Date), CAST(N'1999-05-08' AS Date), N'Проводник', N'М', N'ул. Центральная, 8', N'Самара', N'+79991234647')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (227, N'Лебедева', N'София', N'Борисовна', CAST(N'1997-02-05' AS Date), CAST(N'2026-10-06' AS Date), N'Проводник', N'Ж', N'ул. Советская, 131', N'Москва', N'+79991234648')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (228, N'Кузнецов', N'Дмитрий', N'Борисович', CAST(N'1962-08-09' AS Date), CAST(N'2005-04-08' AS Date), N'Проводник', N'М', N'ул. Пушкина, 112', N'Москва', N'+79991234649')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (229, N'Захарова', N'Ольга', N'Борисовна', CAST(N'1984-12-28' AS Date), CAST(N'2024-10-20' AS Date), N'Проводник', N'Ж', N'ул. Ленина, 22', N'Екатеринбург', N'+79991234650')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (230, N'Морозов', N'Максим', N'Евгеньевич', CAST(N'1978-01-26' AS Date), CAST(N'2010-01-31' AS Date), N'Проводник', N'М', N'ул. Пушкина, 61', N'Новосибирск', N'+79991234651')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (231, N'Захарова', N'Елена', N'Борисовна', CAST(N'1961-08-11' AS Date), CAST(N'2018-04-13' AS Date), N'Проводник', N'Ж', N'ул. Пушкина, 146', N'Казань', N'+79991234652')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (232, N'Васильев', N'Никита', N'Борисович', CAST(N'1998-08-25' AS Date), CAST(N'2017-11-15' AS Date), N'Проводник', N'М', N'ул. Победы, 12', N'Санкт-Петербург', N'+79991234653')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (233, N'Захарова', N'Наталья', N'Сергеевна', CAST(N'1984-10-28' AS Date), CAST(N'2018-12-05' AS Date), N'Проводник', N'Ж', N'ул. Победы, 111', N'Самара', N'+79991234654')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (234, N'Козлов', N'Артём', N'Сергеевич', CAST(N'1981-03-11' AS Date), CAST(N'2001-04-21' AS Date), N'Проводник', N'М', N'ул. Советская, 80', N'Санкт-Петербург', N'+79991234655')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (235, N'Новикова', N'Екатерина', N'Ивановна', CAST(N'1989-09-24' AS Date), CAST(N'2018-02-16' AS Date), N'Проводник', N'Ж', N'ул. Пушкина, 87', N'Екатеринбург', N'+79991234656')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (236, N'Сидоров', N'Артём', N'Евгеньевич', CAST(N'1984-08-23' AS Date), CAST(N'2008-02-06' AS Date), N'Проводник', N'М', N'ул. Советская, 71', N'Екатеринбург', N'+79991234657')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (237, N'Иванова', N'Мария', N'Андреевна', CAST(N'1999-10-23' AS Date), CAST(N'2020-06-18' AS Date), N'Проводник', N'Ж', N'ул. Пушкина, 72', N'Новосибирск', N'+79991234658')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (238, N'Новиков', N'Михаил', N'Алексеевич', CAST(N'1973-08-04' AS Date), CAST(N'2004-03-09' AS Date), N'Проводник', N'М', N'ул. Ленина, 41', N'Екатеринбург', N'+79991234659')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (239, N'Сидорова', N'Мария', N'Ивановна', CAST(N'1988-02-12' AS Date), CAST(N'2022-02-04' AS Date), N'Проводник', N'Ж', N'ул. Лесная, 33', N'Екатеринбург', N'+79991234660')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (240, N'Васильев', N'Егор', N'Васильевич', CAST(N'1960-04-10' AS Date), CAST(N'2024-11-07' AS Date), N'Проводник', N'М', N'ул. Чехова, 148', N'Новосибирск', N'+79991234661')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (241, N'Смирнова', N'Наталья', N'Борисовна', CAST(N'1967-02-02' AS Date), CAST(N'1988-01-28' AS Date), N'Проводник', N'Ж', N'ул. Советская, 61', N'Казань', N'+79991234662')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (242, N'Васильев', N'Александр', N'Борисович', CAST(N'1981-07-17' AS Date), CAST(N'2016-02-27' AS Date), N'Проводник', N'М', N'ул. Мира, 51', N'Москва', N'+79991234663')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (243, N'Захарова', N'Елена', N'Васильевна', CAST(N'1993-06-11' AS Date), CAST(N'2017-08-21' AS Date), N'Проводник', N'Ж', N'ул. Советская, 70', N'Казань', N'+79991234664')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (244, N'Козлов', N'Роман', N'Иванович', CAST(N'1976-06-14' AS Date), CAST(N'2002-03-10' AS Date), N'Проводник', N'М', N'ул. Дружбы, 84', N'Екатеринбург', N'+79991234665')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (245, N'Кузнецова', N'Ольга', N'Борисовна', CAST(N'1999-10-25' AS Date), CAST(N'2019-06-22' AS Date), N'Проводник', N'Ж', N'ул. Чехова, 72', N'Новосибирск', N'+79991234666')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (246, N'Новиков', N'Иван', N'Андреевич', CAST(N'1989-10-29' AS Date), CAST(N'2011-11-05' AS Date), N'Проводник', N'М', N'ул. Центральная, 77', N'Казань', N'+79991234667')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (247, N'Орлова', N'Мария', N'Дмитриевна', CAST(N'1976-10-31' AS Date), CAST(N'1997-07-08' AS Date), N'Проводник', N'Ж', N'ул. Дружбы, 36', N'Санкт-Петербург', N'+79991234668')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (248, N'Сидоров', N'Кирилл', N'Дмитриевич', CAST(N'1998-11-17' AS Date), CAST(N'2026-10-27' AS Date), N'Проводник', N'М', N'ул. Садовая, 113', N'Казань', N'+79991234669')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (249, N'Смирнова', N'Дарья', N'Ивановна', CAST(N'1963-09-10' AS Date), CAST(N'2017-05-10' AS Date), N'Проводник', N'Ж', N'ул. Лесная, 96', N'Казань', N'+79991234670')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (250, N'Кузнецов', N'Дмитрий', N'Андреевич', CAST(N'2003-10-19' AS Date), CAST(N'2024-09-23' AS Date), N'Проводник', N'М', N'ул. Чехова, 20', N'Самара', N'+79991234671')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (251, N'Смирнова', N'Мария', N'Евгеньевна', CAST(N'1994-06-17' AS Date), CAST(N'2015-02-11' AS Date), N'Проводник', N'Ж', N'ул. Советская, 27', N'Казань', N'+79991234672')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (252, N'Орлов', N'Роман', N'Евгеньевич', CAST(N'1986-08-28' AS Date), CAST(N'2018-06-01' AS Date), N'Проводник', N'М', N'ул. Советская, 44', N'Санкт-Петербург', N'+79991234673')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (253, N'Лебедева', N'Алина', N'Ивановна', CAST(N'1998-03-28' AS Date), CAST(N'2021-05-30' AS Date), N'Проводник', N'Ж', N'ул. Дружбы, 90', N'Новосибирск', N'+79991234674')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (254, N'Васильев', N'Егор', N'Викторович', CAST(N'1984-03-20' AS Date), CAST(N'2025-02-06' AS Date), N'Проводник', N'М', N'ул. Садовая, 85', N'Екатеринбург', N'+79991234675')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (255, N'Васильева', N'Алина', N'Сергеевна', CAST(N'1998-08-05' AS Date), CAST(N'2022-08-28' AS Date), N'Проводник', N'Ж', N'ул. Советская, 61', N'Санкт-Петербург', N'+79991234676')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (256, N'Смирнов', N'Максим', N'Викторович', CAST(N'1983-10-24' AS Date), CAST(N'2021-04-02' AS Date), N'Проводник', N'М', N'ул. Советская, 76', N'Казань', N'+79991234677')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (257, N'Сидорова', N'Ольга', N'Ивановна', CAST(N'1994-04-18' AS Date), CAST(N'2012-09-15' AS Date), N'Проводник', N'Ж', N'ул. Победы, 64', N'Новосибирск', N'+79991234678')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (258, N'Иванов', N'Александр', N'Васильевич', CAST(N'1980-03-30' AS Date), CAST(N'2019-04-01' AS Date), N'Проводник', N'М', N'ул. Чехова, 29', N'Москва', N'+79991234679')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (259, N'Кузнецова', N'София', N'Васильевна', CAST(N'2003-07-10' AS Date), CAST(N'2021-10-23' AS Date), N'Проводник', N'Ж', N'ул. Ленина, 99', N'Казань', N'+79991234680')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (260, N'Петров', N'Егор', N'Борисович', CAST(N'1967-01-30' AS Date), CAST(N'2000-08-21' AS Date), N'Проводник', N'М', N'ул. Чехова, 100', N'Новосибирск', N'+79991234681')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (261, N'Орлова', N'Наталья', N'Дмитриевна', CAST(N'1964-05-03' AS Date), CAST(N'2026-03-24' AS Date), N'Проводник', N'Ж', N'ул. Центральная, 122', N'Новосибирск', N'+79991234682')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (262, N'Орлов', N'Роман', N'Сергеевич', CAST(N'1978-10-10' AS Date), CAST(N'2021-06-12' AS Date), N'Проводник', N'М', N'ул. Центральная, 8', N'Санкт-Петербург', N'+79991234683')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (263, N'Морозова', N'Ольга', N'Алексеевна', CAST(N'1998-02-04' AS Date), CAST(N'2021-06-02' AS Date), N'Проводник', N'Ж', N'ул. Чехова, 13', N'Екатеринбург', N'+79991234684')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (264, N'Васильев', N'Иван', N'Александрович', CAST(N'1971-07-20' AS Date), CAST(N'2010-01-19' AS Date), N'Проводник', N'М', N'ул. Дружбы, 29', N'Самара', N'+79991234685')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (265, N'Морозова', N'Ирина', N'Евгеньевна', CAST(N'1973-10-30' AS Date), CAST(N'2022-10-20' AS Date), N'Проводник', N'Ж', N'ул. Дружбы, 92', N'Москва', N'+79991234686')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (266, N'Васильев', N'Иван', N'Васильевич', CAST(N'1963-08-29' AS Date), CAST(N'2005-01-19' AS Date), N'Проводник', N'М', N'ул. Лесная, 67', N'Самара', N'+79991234687')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (267, N'Орлова', N'София', N'Андреевна', CAST(N'1989-08-13' AS Date), CAST(N'2014-12-14' AS Date), N'Начальник поезда', N'Ж', N'ул. Лесная, 45', N'Санкт-Петербург', N'+79991234688')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (268, N'Кузнецов', N'Егор', N'Александрович', CAST(N'2000-06-02' AS Date), CAST(N'2019-12-14' AS Date), N'Машинист', N'М', N'ул. Центральная, 107', N'Самара', N'+79991234689')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (269, N'Иванова', N'Алина', N'Александровна', CAST(N'1992-04-04' AS Date), CAST(N'2014-01-20' AS Date), N'Машинист', N'Ж', N'ул. Чехова, 134', N'Самара', N'+79991234690')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (270, N'Кузнецов', N'Артём', N'Васильевич', CAST(N'1962-11-26' AS Date), CAST(N'1984-07-01' AS Date), N'Транспортная безопасность', N'М', N'ул. Садовая, 24', N'Новосибирск', N'+79991234691')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (271, N'Орлова', N'Наталья', N'Александровна', CAST(N'2001-08-31' AS Date), CAST(N'2023-05-10' AS Date), N'Проводник', N'Ж', N'ул. Советская, 98', N'Санкт-Петербург', N'+79991234692')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (272, N'Кузнецов', N'Артём', N'Дмитриевич', CAST(N'1987-02-20' AS Date), CAST(N'2017-09-30' AS Date), N'Машинист', N'М', N'ул. Пушкина, 118', N'Самара', N'+79991234693')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (273, N'Васильева', N'Екатерина', N'Дмитриевна', CAST(N'1982-03-29' AS Date), CAST(N'2008-09-19' AS Date), N'Механик', N'Ж', N'ул. Пушкина, 37', N'Екатеринбург', N'+79991234694')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (274, N'Сидоров', N'Дмитрий', N'Евгеньевич', CAST(N'1976-08-29' AS Date), CAST(N'2009-05-19' AS Date), N'Машинист', N'М', N'ул. Ленина, 116', N'Казань', N'+79991234695')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (275, N'Смирнова', N'Наталья', N'Александровна', CAST(N'1997-04-09' AS Date), CAST(N'2017-03-08' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Садовая, 50', N'Новосибирск', N'+79991234696')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (276, N'Кузнецов', N'Михаил', N'Евгеньевич', CAST(N'1987-01-13' AS Date), CAST(N'2025-08-16' AS Date), N'Проводник', N'М', N'ул. Лесная, 148', N'Москва', N'+79991234697')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (277, N'Козлова', N'Дарья', N'Алексеевна', CAST(N'1970-08-01' AS Date), CAST(N'2009-06-19' AS Date), N'Машинист', N'Ж', N'ул. Пушкина, 139', N'Москва', N'+79991234698')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (278, N'Сидоров', N'Артём', N'Дмитриевич', CAST(N'1995-02-11' AS Date), CAST(N'2021-10-21' AS Date), N'Проводник', N'М', N'ул. Центральная, 55', N'Казань', N'+79991234699')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (279, N'Смирнова', N'Мария', N'Сергеевна', CAST(N'1996-08-19' AS Date), CAST(N'2015-07-26' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Советская, 86', N'Москва', N'+79991234700')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (280, N'Захаров', N'Артём', N'Евгеньевич', CAST(N'2004-07-20' AS Date), CAST(N'2024-10-27' AS Date), N'Начальник поезда', N'М', N'ул. Мира, 104', N'Екатеринбург', N'+79991234701')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (281, N'Орлова', N'Мария', N'Борисовна', CAST(N'1981-07-11' AS Date), CAST(N'2016-01-12' AS Date), N'Машинист', N'Ж', N'ул. Садовая, 66', N'Екатеринбург', N'+79991234702')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (282, N'Захаров', N'Максим', N'Евгеньевич', CAST(N'1980-01-15' AS Date), CAST(N'2024-08-29' AS Date), N'Транспортная безопасность', N'М', N'ул. Центральная, 32', N'Новосибирск', N'+79991234703')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (283, N'Сидорова', N'Наталья', N'Александровна', CAST(N'2003-09-29' AS Date), CAST(N'2024-04-01' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Ленина, 140', N'Новосибирск', N'+79991234704')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (284, N'Сидоров', N'Егор', N'Дмитриевич', CAST(N'1972-01-15' AS Date), CAST(N'2011-10-28' AS Date), N'Механик', N'М', N'ул. Лесная, 33', N'Екатеринбург', N'+79991234705')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (285, N'Орлова', N'Елена', N'Андреевна', CAST(N'1974-02-13' AS Date), CAST(N'2026-05-12' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Лесная, 53', N'Санкт-Петербург', N'+79991234706')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (286, N'Смирнов', N'Егор', N'Борисович', CAST(N'1973-09-11' AS Date), CAST(N'2006-07-29' AS Date), N'Транспортная безопасность', N'М', N'ул. Чехова, 48', N'Москва', N'+79991234707')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (287, N'Смирнова', N'Дарья', N'Викторовна', CAST(N'1977-05-22' AS Date), CAST(N'2001-09-11' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Дружбы, 7', N'Самара', N'+79991234708')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (288, N'Иванов', N'Егор', N'Алексеевич', CAST(N'1980-06-07' AS Date), CAST(N'2012-08-07' AS Date), N'Кассир-кондуктор', N'М', N'ул. Дружбы, 104', N'Казань', N'+79991234709')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (289, N'Петрова', N'София', N'Дмитриевна', CAST(N'1960-12-12' AS Date), CAST(N'1999-06-10' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Пушкина, 143', N'Новосибирск', N'+79991234710')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (290, N'Смирнов', N'Егор', N'Дмитриевич', CAST(N'1978-06-24' AS Date), CAST(N'2012-04-20' AS Date), N'Машинист', N'М', N'ул. Мира, 19', N'Екатеринбург', N'+79991234711')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (291, N'Захарова', N'Елена', N'Викторовна', CAST(N'1997-08-20' AS Date), CAST(N'2021-05-12' AS Date), N'Машинист', N'Ж', N'ул. Мира, 37', N'Казань', N'+79991234712')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (292, N'Смирнов', N'Михаил', N'Васильевич', CAST(N'1966-01-24' AS Date), CAST(N'2017-01-14' AS Date), N'Проводник', N'М', N'ул. Чехова, 150', N'Москва', N'+79991234713')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (293, N'Орлова', N'Ольга', N'Сергеевна', CAST(N'1970-08-09' AS Date), CAST(N'1998-08-18' AS Date), N'Механик', N'Ж', N'ул. Пушкина, 8', N'Самара', N'+79991234714')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (294, N'Петров', N'Роман', N'Александрович', CAST(N'1996-11-04' AS Date), CAST(N'2016-04-26' AS Date), N'Начальник поезда', N'М', N'ул. Мира, 2', N'Москва', N'+79991234715')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (295, N'Лебедева', N'Екатерина', N'Алексеевна', CAST(N'1974-05-12' AS Date), CAST(N'1993-10-22' AS Date), N'Начальник поезда', N'Ж', N'ул. Мира, 142', N'Самара', N'+79991234716')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (296, N'Васильев', N'Александр', N'Иванович', CAST(N'1981-07-31' AS Date), CAST(N'2002-05-25' AS Date), N'Проводник', N'М', N'ул. Пушкина, 148', N'Екатеринбург', N'+79991234717')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (297, N'Сидорова', N'Наталья', N'Ивановна', CAST(N'1975-07-11' AS Date), CAST(N'2003-07-26' AS Date), N'Начальник поезда', N'Ж', N'ул. Победы, 124', N'Самара', N'+79991234718')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (298, N'Захаров', N'Иван', N'Викторович', CAST(N'1988-02-10' AS Date), CAST(N'2020-05-03' AS Date), N'Кассир-кондуктор', N'М', N'ул. Чехова, 14', N'Екатеринбург', N'+79991234719')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (299, N'Новикова', N'Ирина', N'Александровна', CAST(N'1984-07-30' AS Date), CAST(N'2003-11-15' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Советская, 58', N'Москва', N'+79991234720')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (300, N'Орлов', N'Кирилл', N'Борисович', CAST(N'1965-03-01' AS Date), CAST(N'2018-08-15' AS Date), N'Машинист', N'М', N'ул. Садовая, 89', N'Москва', N'+79991234721')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (301, N'Орлова', N'Елена', N'Ивановна', CAST(N'1978-03-02' AS Date), CAST(N'2010-12-16' AS Date), N'Машинист', N'Ж', N'ул. Садовая, 6', N'Казань', N'+79991234722')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (302, N'Петров', N'Кирилл', N'Васильевич', CAST(N'1970-05-08' AS Date), CAST(N'2015-11-15' AS Date), N'Машинист', N'М', N'ул. Центральная, 56', N'Казань', N'+79991234723')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (303, N'Васильева', N'Наталья', N'Алексеевна', CAST(N'1989-07-03' AS Date), CAST(N'2022-06-19' AS Date), N'Машинист', N'Ж', N'ул. Мира, 107', N'Санкт-Петербург', N'+79991234724')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (304, N'Васильев', N'Михаил', N'Борисович', CAST(N'2002-09-30' AS Date), CAST(N'2025-03-23' AS Date), N'Машинист', N'М', N'ул. Центральная, 40', N'Самара', N'+79991234725')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (305, N'Новикова', N'Мария', N'Сергеевна', CAST(N'1979-12-01' AS Date), CAST(N'2009-02-20' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Мира, 6', N'Екатеринбург', N'+79991234726')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (306, N'Смирнов', N'Артём', N'Евгеньевич', CAST(N'1995-08-30' AS Date), CAST(N'2019-09-20' AS Date), N'Машинист', N'М', N'ул. Мира, 65', N'Санкт-Петербург', N'+79991234727')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (307, N'Петрова', N'Екатерина', N'Алексеевна', CAST(N'1971-03-05' AS Date), CAST(N'2026-07-22' AS Date), N'Начальник поезда', N'Ж', N'ул. Садовая, 63', N'Москва', N'+79991234728')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (308, N'Захаров', N'Артём', N'Дмитриевич', CAST(N'1993-10-22' AS Date), CAST(N'2021-09-26' AS Date), N'Кассир-кондуктор', N'М', N'ул. Ленина, 143', N'Санкт-Петербург', N'+79991234729')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (309, N'Иванова', N'Дарья', N'Викторовна', CAST(N'1967-11-09' AS Date), CAST(N'2019-06-25' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Чехова, 129', N'Санкт-Петербург', N'+79991234730')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (310, N'Захаров', N'Кирилл', N'Алексеевич', CAST(N'1992-02-02' AS Date), CAST(N'2016-04-07' AS Date), N'Начальник поезда', N'М', N'ул. Мира, 5', N'Санкт-Петербург', N'+79991234731')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (311, N'Смирнова', N'София', N'Сергеевна', CAST(N'1986-09-09' AS Date), CAST(N'2018-09-20' AS Date), N'Машинист', N'Ж', N'ул. Центральная, 98', N'Самара', N'+79991234732')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (312, N'Иванов', N'Иван', N'Александрович', CAST(N'1989-11-21' AS Date), CAST(N'2013-04-13' AS Date), N'Кассир-кондуктор', N'М', N'ул. Лесная, 68', N'Казань', N'+79991234733')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (313, N'Смирнова', N'Ирина', N'Сергеевна', CAST(N'1966-06-01' AS Date), CAST(N'2018-06-18' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Дружбы, 82', N'Новосибирск', N'+79991234734')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (314, N'Морозов', N'Михаил', N'Алексеевич', CAST(N'2003-10-24' AS Date), CAST(N'2024-02-28' AS Date), N'Кассир-кондуктор', N'М', N'ул. Ленина, 75', N'Самара', N'+79991234735')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (315, N'Сидорова', N'Дарья', N'Борисовна', CAST(N'1996-11-22' AS Date), CAST(N'2025-07-08' AS Date), N'Механик', N'Ж', N'ул. Мира, 102', N'Новосибирск', N'+79991234736')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (316, N'Новиков', N'Никита', N'Борисович', CAST(N'1998-02-14' AS Date), CAST(N'2026-05-02' AS Date), N'Транспортная безопасность', N'М', N'ул. Ленина, 20', N'Казань', N'+79991234737')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (317, N'Новикова', N'Екатерина', N'Андреевна', CAST(N'1985-05-20' AS Date), CAST(N'2012-05-01' AS Date), N'Механик', N'Ж', N'ул. Ленина, 29', N'Санкт-Петербург', N'+79991234738')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (318, N'Иванов', N'Александр', N'Дмитриевич', CAST(N'1995-05-01' AS Date), CAST(N'2026-01-28' AS Date), N'Проводник', N'М', N'ул. Советская, 25', N'Санкт-Петербург', N'+79991234739')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (319, N'Кузнецова', N'Екатерина', N'Евгеньевна', CAST(N'1998-09-12' AS Date), CAST(N'2021-05-23' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Лесная, 62', N'Санкт-Петербург', N'+79991234740')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (320, N'Орлов', N'Егор', N'Андреевич', CAST(N'1999-12-06' AS Date), CAST(N'2025-08-06' AS Date), N'Транспортная безопасность', N'М', N'ул. Ленина, 144', N'Казань', N'+79991234741')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (321, N'Петрова', N'Мария', N'Евгеньевна', CAST(N'2002-02-13' AS Date), CAST(N'2024-03-11' AS Date), N'Машинист', N'Ж', N'ул. Мира, 73', N'Москва', N'+79991234742')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (322, N'Кузнецов', N'Михаил', N'Борисович', CAST(N'1962-10-04' AS Date), CAST(N'2005-06-04' AS Date), N'Кассир-кондуктор', N'М', N'ул. Победы, 19', N'Санкт-Петербург', N'+79991234743')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (323, N'Смирнова', N'Екатерина', N'Ивановна', CAST(N'2004-04-01' AS Date), CAST(N'2025-12-13' AS Date), N'Начальник поезда', N'Ж', N'ул. Советская, 145', N'Екатеринбург', N'+79991234744')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (324, N'Новиков', N'Егор', N'Андреевич', CAST(N'1990-12-26' AS Date), CAST(N'2015-11-02' AS Date), N'Начальник поезда', N'М', N'ул. Чехова, 44', N'Санкт-Петербург', N'+79991234745')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (325, N'Смирнова', N'Ольга', N'Андреевна', CAST(N'1966-04-20' AS Date), CAST(N'2007-12-15' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Садовая, 37', N'Казань', N'+79991234746')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (326, N'Орлов', N'Артём', N'Васильевич', CAST(N'1965-01-10' AS Date), CAST(N'2026-05-04' AS Date), N'Начальник поезда', N'М', N'ул. Лесная, 85', N'Москва', N'+79991234747')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (327, N'Петрова', N'Ирина', N'Алексеевна', CAST(N'1974-05-31' AS Date), CAST(N'2015-11-25' AS Date), N'Начальник поезда', N'Ж', N'ул. Советская, 90', N'Самара', N'+79991234748')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (328, N'Лебедев', N'Дмитрий', N'Дмитриевич', CAST(N'1979-09-26' AS Date), CAST(N'2003-01-26' AS Date), N'Механик', N'М', N'ул. Дружбы, 134', N'Самара', N'+79991234749')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (329, N'Морозова', N'Ольга', N'Борисовна', CAST(N'1963-11-02' AS Date), CAST(N'1982-06-25' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Советская, 101', N'Новосибирск', N'+79991234750')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (330, N'Морозов', N'Максим', N'Иванович', CAST(N'1983-01-25' AS Date), CAST(N'2015-09-26' AS Date), N'Кассир-кондуктор', N'М', N'ул. Пушкина, 81', N'Санкт-Петербург', N'+79991234751')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (331, N'Лебедева', N'Анна', N'Викторовна', CAST(N'1976-04-18' AS Date), CAST(N'2001-10-19' AS Date), N'Проводник', N'Ж', N'ул. Пушкина, 55', N'Казань', N'+79991234752')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (332, N'Орлов', N'Егор', N'Васильевич', CAST(N'2000-02-18' AS Date), CAST(N'2023-07-16' AS Date), N'Транспортная безопасность', N'М', N'ул. Чехова, 89', N'Екатеринбург', N'+79991234753')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (333, N'Иванова', N'София', N'Ивановна', CAST(N'1997-11-01' AS Date), CAST(N'2025-04-05' AS Date), N'Начальник поезда', N'Ж', N'ул. Садовая, 122', N'Санкт-Петербург', N'+79991234754')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (334, N'Морозов', N'Роман', N'Александрович', CAST(N'1991-06-15' AS Date), CAST(N'2025-01-15' AS Date), N'Проводник', N'М', N'ул. Садовая, 78', N'Москва', N'+79991234755')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (335, N'Кузнецова', N'Наталья', N'Сергеевна', CAST(N'1991-07-16' AS Date), CAST(N'2011-12-02' AS Date), N'Механик', N'Ж', N'ул. Пушкина, 56', N'Казань', N'+79991234756')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (336, N'Орлов', N'Иван', N'Борисович', CAST(N'1991-07-12' AS Date), CAST(N'2023-02-24' AS Date), N'Начальник поезда', N'М', N'ул. Садовая, 122', N'Новосибирск', N'+79991234757')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (337, N'Морозова', N'Наталья', N'Сергеевна', CAST(N'1989-12-31' AS Date), CAST(N'2021-09-22' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Пушкина, 68', N'Казань', N'+79991234758')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (338, N'Морозов', N'Максим', N'Викторович', CAST(N'1998-04-21' AS Date), CAST(N'2023-12-03' AS Date), N'Начальник поезда', N'М', N'ул. Советская, 36', N'Новосибирск', N'+79991234759')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (339, N'Козлова', N'София', N'Алексеевна', CAST(N'1965-01-09' AS Date), CAST(N'1996-01-27' AS Date), N'Машинист', N'Ж', N'ул. Дружбы, 60', N'Москва', N'+79991234760')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (340, N'Смирнов', N'Михаил', N'Алексеевич', CAST(N'1992-03-10' AS Date), CAST(N'2010-07-16' AS Date), N'Механик', N'М', N'ул. Чехова, 27', N'Екатеринбург', N'+79991234761')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (341, N'Морозова', N'Алина', N'Борисовна', CAST(N'1960-02-28' AS Date), CAST(N'2016-01-16' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Центральная, 73', N'Санкт-Петербург', N'+79991234762')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (342, N'Сидоров', N'Дмитрий', N'Евгеньевич', CAST(N'1983-05-02' AS Date), CAST(N'2001-08-18' AS Date), N'Начальник поезда', N'М', N'ул. Победы, 58', N'Самара', N'+79991234763')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (343, N'Сидорова', N'Ольга', N'Викторовна', CAST(N'1988-03-30' AS Date), CAST(N'2009-01-23' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Победы, 115', N'Казань', N'+79991234764')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (344, N'Смирнов', N'Роман', N'Викторович', CAST(N'1991-07-21' AS Date), CAST(N'2025-04-08' AS Date), N'Транспортная безопасность', N'М', N'ул. Мира, 21', N'Екатеринбург', N'+79991234765')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (345, N'Иванова', N'Елена', N'Борисовна', CAST(N'1999-01-12' AS Date), CAST(N'2019-05-29' AS Date), N'Механик', N'Ж', N'ул. Победы, 117', N'Санкт-Петербург', N'+79991234766')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (346, N'Орлов', N'Роман', N'Васильевич', CAST(N'1996-08-22' AS Date), CAST(N'2023-01-07' AS Date), N'Машинист', N'М', N'ул. Лесная, 109', N'Казань', N'+79991234767')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (347, N'Смирнова', N'София', N'Евгеньевна', CAST(N'1961-01-31' AS Date), CAST(N'2023-10-26' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Чехова, 36', N'Москва', N'+79991234768')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (348, N'Смирнов', N'Максим', N'Евгеньевич', CAST(N'1994-06-09' AS Date), CAST(N'2018-02-21' AS Date), N'Машинист', N'М', N'ул. Дружбы, 64', N'Москва', N'+79991234769')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (349, N'Захарова', N'Анна', N'Алексеевна', CAST(N'1981-08-23' AS Date), CAST(N'2009-01-01' AS Date), N'Машинист', N'Ж', N'ул. Чехова, 22', N'Новосибирск', N'+79991234770')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (350, N'Иванов', N'Максим', N'Борисович', CAST(N'2001-06-13' AS Date), CAST(N'2019-12-09' AS Date), N'Машинист', N'М', N'ул. Чехова, 61', N'Казань', N'+79991234771')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (351, N'Козлова', N'Мария', N'Васильевна', CAST(N'1960-05-11' AS Date), CAST(N'2008-11-08' AS Date), N'Машинист', N'Ж', N'ул. Советская, 11', N'Самара', N'+79991234772')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (352, N'Орлов', N'Егор', N'Александрович', CAST(N'1968-06-12' AS Date), CAST(N'1997-03-02' AS Date), N'Кассир-кондуктор', N'М', N'ул. Дружбы, 30', N'Санкт-Петербург', N'+79991234773')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (353, N'Новикова', N'Ирина', N'Андреевна', CAST(N'2001-12-18' AS Date), CAST(N'2023-03-22' AS Date), N'Машинист', N'Ж', N'ул. Чехова, 56', N'Казань', N'+79991234774')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (354, N'Лебедев', N'Кирилл', N'Евгеньевич', CAST(N'1977-10-01' AS Date), CAST(N'2021-02-26' AS Date), N'Кассир-кондуктор', N'М', N'ул. Лесная, 61', N'Новосибирск', N'+79991234775')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (355, N'Смирнова', N'Ирина', N'Викторовна', CAST(N'1963-10-08' AS Date), CAST(N'1997-04-06' AS Date), N'Начальник поезда', N'Ж', N'ул. Центральная, 41', N'Новосибирск', N'+79991234776')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (356, N'Кузнецов', N'Никита', N'Дмитриевич', CAST(N'1976-09-27' AS Date), CAST(N'2026-06-08' AS Date), N'Проводник', N'М', N'ул. Чехова, 14', N'Москва', N'+79991234777')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (357, N'Захарова', N'Ирина', N'Ивановна', CAST(N'1960-12-21' AS Date), CAST(N'2013-04-25' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Садовая, 148', N'Екатеринбург', N'+79991234778')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (358, N'Лебедев', N'Михаил', N'Алексеевич', CAST(N'1965-09-01' AS Date), CAST(N'2018-11-05' AS Date), N'Машинист', N'М', N'ул. Лесная, 7', N'Самара', N'+79991234779')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (359, N'Петрова', N'Наталья', N'Андреевна', CAST(N'1966-11-27' AS Date), CAST(N'2004-04-16' AS Date), N'Механик', N'Ж', N'ул. Ленина, 1', N'Самара', N'+79991234780')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (360, N'Козлов', N'Егор', N'Васильевич', CAST(N'1960-08-31' AS Date), CAST(N'2021-09-30' AS Date), N'Проводник', N'М', N'ул. Советская, 150', N'Казань', N'+79991234781')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (361, N'Смирнова', N'Наталья', N'Андреевна', CAST(N'1980-10-15' AS Date), CAST(N'2006-09-11' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Чехова, 26', N'Санкт-Петербург', N'+79991234782')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (362, N'Козлов', N'Максим', N'Васильевич', CAST(N'2002-09-15' AS Date), CAST(N'2023-06-28' AS Date), N'Машинист', N'М', N'ул. Лесная, 39', N'Екатеринбург', N'+79991234783')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (363, N'Петрова', N'Екатерина', N'Борисовна', CAST(N'1962-10-19' AS Date), CAST(N'1996-03-13' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Советская, 39', N'Новосибирск', N'+79991234784')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (364, N'Лебедев', N'Иван', N'Иванович', CAST(N'1991-02-17' AS Date), CAST(N'2018-06-29' AS Date), N'Проводник', N'М', N'ул. Ленина, 47', N'Самара', N'+79991234785')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (365, N'Иванова', N'Дарья', N'Алексеевна', CAST(N'1961-11-25' AS Date), CAST(N'1986-11-05' AS Date), N'Начальник поезда', N'Ж', N'ул. Дружбы, 32', N'Самара', N'+79991234786')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (366, N'Васильев', N'Александр', N'Алексеевич', CAST(N'1968-06-29' AS Date), CAST(N'2011-02-26' AS Date), N'Машинист', N'М', N'ул. Садовая, 138', N'Санкт-Петербург', N'+79991234787')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (367, N'Петрова', N'София', N'Викторовна', CAST(N'1974-06-16' AS Date), CAST(N'1998-11-15' AS Date), N'Начальник поезда', N'Ж', N'ул. Садовая, 69', N'Санкт-Петербург', N'+79991234788')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (368, N'Кузнецов', N'Кирилл', N'Дмитриевич', CAST(N'1980-08-17' AS Date), CAST(N'1999-10-08' AS Date), N'Проводник', N'М', N'ул. Советская, 137', N'Самара', N'+79991234789')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (369, N'Сидорова', N'София', N'Андреевна', CAST(N'1979-02-11' AS Date), CAST(N'2008-03-31' AS Date), N'Механик', N'Ж', N'ул. Садовая, 100', N'Казань', N'+79991234790')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (370, N'Козлов', N'Михаил', N'Иванович', CAST(N'2001-04-14' AS Date), CAST(N'2025-08-26' AS Date), N'Начальник поезда', N'М', N'ул. Ленина, 115', N'Екатеринбург', N'+79991234791')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (371, N'Иванова', N'Ирина', N'Андреевна', CAST(N'1963-03-25' AS Date), CAST(N'2023-06-12' AS Date), N'Машинист', N'Ж', N'ул. Садовая, 28', N'Новосибирск', N'+79991234792')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (372, N'Иванов', N'Никита', N'Васильевич', CAST(N'1962-03-30' AS Date), CAST(N'1987-04-26' AS Date), N'Механик', N'М', N'ул. Лесная, 115', N'Москва', N'+79991234793')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (373, N'Петрова', N'Наталья', N'Сергеевна', CAST(N'1997-02-04' AS Date), CAST(N'2026-03-29' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Мира, 54', N'Самара', N'+79991234794')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (374, N'Новиков', N'Александр', N'Андреевич', CAST(N'1968-09-02' AS Date), CAST(N'2011-04-25' AS Date), N'Машинист', N'М', N'ул. Дружбы, 27', N'Новосибирск', N'+79991234795')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (375, N'Иванова', N'Наталья', N'Дмитриевна', CAST(N'1974-02-17' AS Date), CAST(N'1996-06-13' AS Date), N'Механик', N'Ж', N'ул. Лесная, 127', N'Новосибирск', N'+79991234796')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (376, N'Морозов', N'Артём', N'Викторович', CAST(N'1969-03-02' AS Date), CAST(N'2013-12-07' AS Date), N'Кассир-кондуктор', N'М', N'ул. Лесная, 98', N'Санкт-Петербург', N'+79991234797')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (377, N'Захарова', N'Мария', N'Алексеевна', CAST(N'1994-06-11' AS Date), CAST(N'2015-11-07' AS Date), N'Механик', N'Ж', N'ул. Ленина, 123', N'Екатеринбург', N'+79991234798')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (378, N'Захаров', N'Егор', N'Борисович', CAST(N'1963-04-06' AS Date), CAST(N'1994-04-08' AS Date), N'Машинист', N'М', N'ул. Мира, 59', N'Казань', N'+79991234799')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (379, N'Морозова', N'Ирина', N'Андреевна', CAST(N'1972-01-11' AS Date), CAST(N'2005-11-09' AS Date), N'Машинист', N'Ж', N'ул. Ленина, 148', N'Москва', N'+79991234800')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (380, N'Васильев', N'Артём', N'Дмитриевич', CAST(N'1986-07-06' AS Date), CAST(N'2023-08-06' AS Date), N'Механик', N'М', N'ул. Дружбы, 83', N'Екатеринбург', N'+79991234801')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (381, N'Козлова', N'Ирина', N'Алексеевна', CAST(N'1980-10-23' AS Date), CAST(N'2004-06-08' AS Date), N'Механик', N'Ж', N'ул. Садовая, 119', N'Новосибирск', N'+79991234802')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (382, N'Лебедев', N'Михаил', N'Дмитриевич', CAST(N'1971-05-18' AS Date), CAST(N'2014-11-07' AS Date), N'Транспортная безопасность', N'М', N'ул. Победы, 141', N'Новосибирск', N'+79991234803')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (383, N'Сидорова', N'София', N'Васильевна', CAST(N'1998-11-01' AS Date), CAST(N'2024-12-02' AS Date), N'Транспортная безопасность', N'Ж', N'ул. Дружбы, 143', N'Новосибирск', N'+79991234804')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (384, N'Лебедев', N'Егор', N'Евгеньевич', CAST(N'1974-11-17' AS Date), CAST(N'2008-04-07' AS Date), N'Механик', N'М', N'ул. Советская, 114', N'Новосибирск', N'+79991234805')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (385, N'Кузнецова', N'Алина', N'Алексеевна', CAST(N'1980-07-20' AS Date), CAST(N'2012-08-28' AS Date), N'Кассир-кондуктор', N'Ж', N'ул. Ленина, 62', N'Москва', N'+79991234806')
GO
INSERT [dbo].[Rabotniki] ([ID_Rabotnika], [Familia], [Name], [Otchestvo], [Data_rozhdenia], [Data_postuplenia], [Dolzhnost], [Gender], [Address], [Gorod], [Telefon]) VALUES (386, N'Козлов', N'Артём', N'Борисович', CAST(N'1996-04-23' AS Date), CAST(N'2014-07-14' AS Date), N'Машинист', N'М', N'ул. Садовая, 98', N'Екатеринбург', N'+79991234807')
GO
SET IDENTITY_INSERT [dbo].[Raspisanie] ON 
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (1, 1, CAST(N'2025-01-10' AS Date), CAST(N'08:00:00' AS Time), N'Москва', CAST(N'2025-01-12' AS Date), CAST(N'10:30:00' AS Time), N'Владивосток')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (2, 2, CAST(N'2025-01-11' AS Date), CAST(N'09:15:00' AS Time), N'Санкт-Петербург', CAST(N'2025-01-11' AS Date), CAST(N'14:45:00' AS Time), N'Москва')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (4, 4, CAST(N'2025-01-13' AS Date), CAST(N'14:00:00' AS Time), N'Казань', CAST(N'2025-01-14' AS Date), CAST(N'08:20:00' AS Time), N'Москва')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (5, 5, CAST(N'2025-01-14' AS Date), CAST(N'11:30:00' AS Time), N'Москва', CAST(N'2025-01-15' AS Date), CAST(N'06:15:00' AS Time), N'Новосибирск')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (6, 6, CAST(N'2025-01-15' AS Date), CAST(N'06:30:00' AS Time), N'Новосибирск', CAST(N'2025-01-15' AS Date), CAST(N'10:00:00' AS Time), N'Омск')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (7, 7, CAST(N'2025-01-16' AS Date), CAST(N'22:00:00' AS Time), N'Москва', CAST(N'2025-01-17' AS Date), CAST(N'09:45:00' AS Time), N'Екатеринбург')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (8, 8, CAST(N'2025-01-17' AS Date), CAST(N'10:00:00' AS Time), N'Екатеринбург', CAST(N'2025-01-17' AS Date), CAST(N'14:30:00' AS Time), N'Челябинск')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (9, 9, CAST(N'2025-01-18' AS Date), CAST(N'07:45:00' AS Time), N'Москва', CAST(N'2025-01-18' AS Date), CAST(N'10:15:00' AS Time), N'Нижний Новгород')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (10, 10, CAST(N'2025-01-19' AS Date), CAST(N'15:00:00' AS Time), N'Самара', CAST(N'2025-01-20' AS Date), CAST(N'05:30:00' AS Time), N'Москва')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (11, 11, CAST(N'2025-01-20' AS Date), CAST(N'08:20:00' AS Time), N'Москва', CAST(N'2025-01-21' AS Date), CAST(N'20:00:00' AS Time), N'Сочи')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (12, 12, CAST(N'2025-01-21' AS Date), CAST(N'06:00:00' AS Time), N'Сочи', CAST(N'2025-01-22' AS Date), CAST(N'18:30:00' AS Time), N'Москва')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (13, 13, CAST(N'2025-01-22' AS Date), CAST(N'23:00:00' AS Time), N'Москва', CAST(N'2025-01-24' AS Date), CAST(N'06:00:00' AS Time), N'Омск')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (14, 14, CAST(N'2025-01-23' AS Date), CAST(N'12:00:00' AS Time), N'Казань', CAST(N'2025-01-23' AS Date), CAST(N'16:30:00' AS Time), N'Самара')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (15, 15, CAST(N'2025-01-24' AS Date), CAST(N'07:00:00' AS Time), N'Москва', CAST(N'2025-01-24' AS Date), CAST(N'09:00:00' AS Time), N'Нижний Новгород')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (16, 16, CAST(N'2025-01-25' AS Date), CAST(N'18:00:00' AS Time), N'Новосибирск', CAST(N'2025-01-27' AS Date), CAST(N'10:15:00' AS Time), N'Москва')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (17, 17, CAST(N'2025-01-26' AS Date), CAST(N'09:00:00' AS Time), N'Санкт-Петербург', CAST(N'2025-01-26' AS Date), CAST(N'14:00:00' AS Time), N'Псков')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (18, 18, CAST(N'2025-01-27' AS Date), CAST(N'05:30:00' AS Time), N'Москва', CAST(N'2025-01-27' AS Date), CAST(N'07:30:00' AS Time), N'Тула')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (19, 19, CAST(N'2025-01-28' AS Date), CAST(N'20:00:00' AS Time), N'Ростов-на-Дону', CAST(N'2025-01-29' AS Date), CAST(N'08:00:00' AS Time), N'Москва')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (20, 20, CAST(N'2025-01-29' AS Date), CAST(N'10:30:00' AS Time), N'Москва', CAST(N'2025-01-30' AS Date), CAST(N'22:00:00' AS Time), N'Красноярск')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (21, 21, CAST(N'2025-01-30' AS Date), CAST(N'06:00:00' AS Time), N'Москва', CAST(N'2025-01-30' AS Date), CAST(N'07:20:00' AS Time), N'Тверь')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (22, 22, CAST(N'2025-01-31' AS Date), CAST(N'14:00:00' AS Time), N'Казань', CAST(N'2025-02-01' AS Date), CAST(N'06:30:00' AS Time), N'Новосибирск')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (23, 23, CAST(N'2025-02-01' AS Date), CAST(N'09:45:00' AS Time), N'Санкт-Петербург', CAST(N'2025-02-01' AS Date), CAST(N'15:00:00' AS Time), N'Вологда')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (24, 24, CAST(N'2025-02-02' AS Date), CAST(N'07:00:00' AS Time), N'Москва', CAST(N'2025-02-02' AS Date), CAST(N'08:30:00' AS Time), N'Рязань')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (25, 25, CAST(N'2025-02-03' AS Date), CAST(N'22:30:00' AS Time), N'Москва', CAST(N'2025-02-05' AS Date), CAST(N'14:00:00' AS Time), N'Владивосток')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (30, 25, CAST(N'2025-02-03' AS Date), CAST(N'22:30:00' AS Time), N'Москва', CAST(N'2025-02-05' AS Date), CAST(N'14:00:00' AS Time), N'Рязань')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (31, 4, CAST(N'2026-10-29' AS Date), CAST(N'23:59:00' AS Time), N'Москва', CAST(N'2026-10-30' AS Date), CAST(N'16:33:00' AS Time), N'Казань')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (32, 1, CAST(N'2026-11-08' AS Date), CAST(N'23:33:00' AS Time), N'Красноярск', CAST(N'2026-11-09' AS Date), CAST(N'23:34:00' AS Time), N'Москва')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (34, 2, CAST(N'2026-11-08' AS Date), CAST(N'23:33:00' AS Time), N'Владивосток', CAST(N'2026-11-27' AS Date), CAST(N'23:33:00' AS Time), N'Вологда')
GO
INSERT [dbo].[Raspisanie] ([ID_reysa], [ID_poezda], [Data_otprav], [Otprav_time], [Mesto_otprav], [Data_prib], [Prib_time], [Mesto_prib]) VALUES (35, 1, CAST(N'2026-11-27' AS Date), CAST(N'23:23:00' AS Time), N'Екатеринбург', CAST(N'2026-11-28' AS Date), CAST(N'01:23:00' AS Time), N'Казань')
GO
SET IDENTITY_INSERT [dbo].[Raspisanie] OFF
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (1, 2)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (2, 8)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (3, 2)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (4, 6)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (7, 3)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (9, 4)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (10, 2)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (12, 13)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (13, 5)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (14, 7)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (15, 2)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (17, 29)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (18, 2)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (21, 28)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (22, 9)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (23, 2)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (25, 30)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (27, 11)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (28, 14)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (29, 19)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (32, 7)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (33, 8)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (35, 14)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (38, 6)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (40, 13)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (41, 11)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (42, 21)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (43, 4)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (44, 10)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (45, 11)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (46, 10)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (47, 18)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (50, 10)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (51, 13)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (52, 3)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (55, 19)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (57, 15)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (58, 13)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (60, 15)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (61, 3)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (63, 18)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (64, 5)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (65, 6)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (66, 15)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (68, 16)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (69, 16)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (70, 20)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (71, 4)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (72, 9)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (73, 7)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (74, 19)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (76, 13)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (79, 17)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (83, 12)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (87, 14)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (88, 6)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (89, 9)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (91, 8)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (93, 11)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (95, 3)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (96, 8)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (97, 6)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (98, 21)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (100, 17)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (101, 9)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (103, 4)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (104, 20)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (105, 7)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (106, 6)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (107, 20)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (110, 5)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (113, 8)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (114, 12)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (117, 18)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (118, 7)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (120, 12)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (121, 10)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (125, 12)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (126, 11)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (130, 10)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (134, 12)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (135, 17)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (136, 28)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (137, 5)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (139, 3)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (140, 13)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (141, 4)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (142, 5)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (143, 16)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (145, 9)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (146, 21)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (147, 29)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (150, 17)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (152, 15)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (155, 24)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (160, 14)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (168, 27)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (170, 30)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (173, 27)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (174, 29)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (176, 21)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (178, 21)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (189, 28)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (191, 28)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (193, 20)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (195, 25)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (206, 18)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (209, 19)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (210, 22)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (215, 20)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (218, 25)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (229, 26)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (231, 23)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (232, 18)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (233, 24)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (234, 30)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (240, 15)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (242, 14)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (243, 23)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (254, 16)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (255, 19)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (258, 26)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (264, 16)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (266, 17)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (273, 23)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (280, 22)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (282, 2)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (284, 30)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (291, 26)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (295, 26)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (296, 2)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (303, 23)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (304, 24)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (308, 29)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (310, 24)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (324, 29)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (333, 25)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (338, 28)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (345, 25)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (349, 29)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (350, 27)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (359, 27)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (365, 23)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (366, 22)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (370, 27)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (371, 30)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (372, 26)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (375, 28)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (377, 24)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (378, 25)
GO
INSERT [dbo].[Sostav_Brigad] ([ID_Rabotnika], [ID_brigadi]) VALUES (380, 22)
GO
SET ANSI_PADDING ON
GO
/****** Object:  Index [UQ_Rabotniki_Telefon]    Script Date: 30.11.2026 17:44:37 ******/
ALTER TABLE [dbo].[Rabotniki] ADD  CONSTRAINT [UQ_Rabotniki_Telefon] UNIQUE NONCLUSTERED 
(
	[Telefon] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, IGNORE_DUP_KEY = OFF, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON) ON [PRIMARY]
GO
ALTER TABLE [dbo].[Brigadi]  WITH CHECK ADD  CONSTRAINT [FK_Brigadi_Poezda] FOREIGN KEY([ID_poezda])
REFERENCES [dbo].[Poezda] ([ID_poezda])
ON UPDATE CASCADE
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[Brigadi] CHECK CONSTRAINT [FK_Brigadi_Poezda]
GO
ALTER TABLE [dbo].[Prodazhi]  WITH CHECK ADD  CONSTRAINT [FK_Prodazhi_Reys] FOREIGN KEY([ID_reysa])
REFERENCES [dbo].[Raspisanie] ([ID_reysa])
ON UPDATE CASCADE
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[Prodazhi] CHECK CONSTRAINT [FK_Prodazhi_Reys]
GO
ALTER TABLE [dbo].[Raspisanie]  WITH CHECK ADD  CONSTRAINT [FK_Raspisanie_Poezda] FOREIGN KEY([ID_poezda])
REFERENCES [dbo].[Poezda] ([ID_poezda])
ON UPDATE CASCADE
GO
ALTER TABLE [dbo].[Raspisanie] CHECK CONSTRAINT [FK_Raspisanie_Poezda]
GO
ALTER TABLE [dbo].[Sostav_Brigad]  WITH CHECK ADD  CONSTRAINT [FK_Sostav_Brigada] FOREIGN KEY([ID_brigadi])
REFERENCES [dbo].[Brigadi] ([ID_brigadi])
GO
ALTER TABLE [dbo].[Sostav_Brigad] CHECK CONSTRAINT [FK_Sostav_Brigada]
GO
ALTER TABLE [dbo].[Sostav_Brigad]  WITH CHECK ADD  CONSTRAINT [FK_Sostav_Rabotnik] FOREIGN KEY([ID_Rabotnika])
REFERENCES [dbo].[Rabotniki] ([ID_Rabotnika])
ON UPDATE CASCADE
ON DELETE CASCADE
GO
ALTER TABLE [dbo].[Sostav_Brigad] CHECK CONSTRAINT [FK_Sostav_Rabotnik]
GO
ALTER TABLE [dbo].[Poezda]  WITH CHECK ADD  CONSTRAINT [CK_Poezda_Tip] CHECK  (([Tip_poezda]='Высокоскоростной' OR [Tip_poezda]='Скоростной' OR [Tip_poezda]='Общий'))
GO
ALTER TABLE [dbo].[Poezda] CHECK CONSTRAINT [CK_Poezda_Tip]
GO
ALTER TABLE [dbo].[Poezda]  WITH CHECK ADD  CONSTRAINT [CK_Poezda_Vagony] CHECK  (([Kol_vagonov]>(0)))
GO
ALTER TABLE [dbo].[Poezda] CHECK CONSTRAINT [CK_Poezda_Vagony]
GO
ALTER TABLE [dbo].[Prodazhi]  WITH CHECK ADD  CONSTRAINT [CK_Prodazhi_Kol] CHECK  (([Kol_billetov]>(0)))
GO
ALTER TABLE [dbo].[Prodazhi] CHECK CONSTRAINT [CK_Prodazhi_Kol]
GO
ALTER TABLE [dbo].[Prodazhi]  WITH CHECK ADD  CONSTRAINT [CK_Prodazhi_Lgoti] CHECK  (([Lgoti]='Дети' OR [Lgoti]='Ветеран' OR [Lgoti]='Инвалид' OR [Lgoti]='Студент' OR [Lgoti]='Пенсионер' OR [Lgoti] IS NULL))
GO
ALTER TABLE [dbo].[Prodazhi] CHECK CONSTRAINT [CK_Prodazhi_Lgoti]
GO
ALTER TABLE [dbo].[Prodazhi]  WITH CHECK ADD  CONSTRAINT [CK_Prodazhi_Stoimost] CHECK  (([Stoimost]>(0)))
GO
ALTER TABLE [dbo].[Prodazhi] CHECK CONSTRAINT [CK_Prodazhi_Stoimost]
GO
ALTER TABLE [dbo].[Rabotniki]  WITH CHECK ADD  CONSTRAINT [CK_Rabotniki_Dates] CHECK  (([Data_postuplenia]>[Data_rozhdenia]))
GO
ALTER TABLE [dbo].[Rabotniki] CHECK CONSTRAINT [CK_Rabotniki_Dates]
GO
ALTER TABLE [dbo].[Rabotniki]  WITH CHECK ADD  CONSTRAINT [CK_Rabotniki_Dolzhnost] CHECK  (([Dolzhnost]='Механик' OR [Dolzhnost]='Начальник поезда' OR [Dolzhnost]='Кассир-кондуктор' OR [Dolzhnost]='Транспортная безопасность' OR [Dolzhnost]='Проводник' OR [Dolzhnost]='Машинист'))
GO
ALTER TABLE [dbo].[Rabotniki] CHECK CONSTRAINT [CK_Rabotniki_Dolzhnost]
GO
ALTER TABLE [dbo].[Rabotniki]  WITH CHECK ADD  CONSTRAINT [CK_Rabotniki_Gender] CHECK  (([Gender]='Ж' OR [Gender]='М'))
GO
ALTER TABLE [dbo].[Rabotniki] CHECK CONSTRAINT [CK_Rabotniki_Gender]
GO
ALTER TABLE [dbo].[Raspisanie]  WITH CHECK ADD  CONSTRAINT [CK_Raspisanie_Dates] CHECK  (([Data_prib]>=[Data_otprav]))
GO
ALTER TABLE [dbo].[Raspisanie] CHECK CONSTRAINT [CK_Raspisanie_Dates]
GO
EXEC sys.sp_addextendedproperty @name=N'MS_DiagramPane1', @value=N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[17] 4[15] 2[7] 3) )"
      End
      Begin PaneConfiguration = 1
         NumPanes = 3
         Configuration = "(H (1 [50] 4 [25] 3))"
      End
      Begin PaneConfiguration = 2
         NumPanes = 3
         Configuration = "(H (1 [50] 2 [25] 3))"
      End
      Begin PaneConfiguration = 3
         NumPanes = 3
         Configuration = "(H (4 [30] 2 [40] 3))"
      End
      Begin PaneConfiguration = 4
         NumPanes = 2
         Configuration = "(H (1 [56] 3))"
      End
      Begin PaneConfiguration = 5
         NumPanes = 2
         Configuration = "(H (2 [66] 3))"
      End
      Begin PaneConfiguration = 6
         NumPanes = 2
         Configuration = "(H (4 [50] 3))"
      End
      Begin PaneConfiguration = 7
         NumPanes = 1
         Configuration = "(V (3))"
      End
      Begin PaneConfiguration = 8
         NumPanes = 3
         Configuration = "(H (1[56] 4[18] 2) )"
      End
      Begin PaneConfiguration = 9
         NumPanes = 2
         Configuration = "(H (1 [75] 4))"
      End
      Begin PaneConfiguration = 10
         NumPanes = 2
         Configuration = "(H (1[66] 2) )"
      End
      Begin PaneConfiguration = 11
         NumPanes = 2
         Configuration = "(H (4 [60] 2))"
      End
      Begin PaneConfiguration = 12
         NumPanes = 1
         Configuration = "(H (1) )"
      End
      Begin PaneConfiguration = 13
         NumPanes = 1
         Configuration = "(V (4))"
      End
      Begin PaneConfiguration = 14
         NumPanes = 1
         Configuration = "(V (2))"
      End
      ActivePaneConfig = 0
   End
   Begin DiagramPane = 
      Begin Origin = 
         Top = 0
         Left = 0
      End
      Begin Tables = 
         Begin Table = "b"
            Begin Extent = 
               Top = 6
               Left = 42
               Bottom = 110
               Right = 224
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "p"
            Begin Extent = 
               Top = 6
               Left = 266
               Bottom = 148
               Right = 448
            End
            DisplayFlags = 280
            TopColumn = 0
         End
      End
   End
   Begin SQLPane = 
   End
   Begin DataPane = 
      Begin ParameterDefaults = ""
      End
      Begin ColumnWidths = 9
         Width = 284
         Width = 2364
         Width = 2228
         Width = 1358
         Width = 1943
         Width = 1358
         Width = 1358
         Width = 1358
         Width = 1358
      End
   End
   Begin CriteriaPane = 
      Begin ColumnWidths = 11
         Column = 1440
         Alias = 2391
         Table = 1170
         Output = 720
         Append = 1400
         NewValue = 1170
         SortType = 1350
         SortOrder = 1410
         GroupBy = 1350
         Filter = 1350
         Or = 1350
         Or = 1350
         Or = 1350
      End
   End
End
' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'VIEW',@level1name=N'brigadi_k_tipu_poezda'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_DiagramPaneCount', @value=1 , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'VIEW',@level1name=N'brigadi_k_tipu_poezda'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_DiagramPane1', @value=N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[21] 4[4] 2[8] 3) )"
      End
      Begin PaneConfiguration = 1
         NumPanes = 3
         Configuration = "(H (1 [50] 4 [25] 3))"
      End
      Begin PaneConfiguration = 2
         NumPanes = 3
         Configuration = "(H (1 [50] 2 [25] 3))"
      End
      Begin PaneConfiguration = 3
         NumPanes = 3
         Configuration = "(H (4 [30] 2 [40] 3))"
      End
      Begin PaneConfiguration = 4
         NumPanes = 2
         Configuration = "(H (1 [56] 3))"
      End
      Begin PaneConfiguration = 5
         NumPanes = 2
         Configuration = "(H (2 [66] 3))"
      End
      Begin PaneConfiguration = 6
         NumPanes = 2
         Configuration = "(H (4 [50] 3))"
      End
      Begin PaneConfiguration = 7
         NumPanes = 1
         Configuration = "(V (3))"
      End
      Begin PaneConfiguration = 8
         NumPanes = 3
         Configuration = "(H (1[56] 4[18] 2) )"
      End
      Begin PaneConfiguration = 9
         NumPanes = 2
         Configuration = "(H (1 [75] 4))"
      End
      Begin PaneConfiguration = 10
         NumPanes = 2
         Configuration = "(H (1[66] 2) )"
      End
      Begin PaneConfiguration = 11
         NumPanes = 2
         Configuration = "(H (4 [60] 2))"
      End
      Begin PaneConfiguration = 12
         NumPanes = 1
         Configuration = "(H (1) )"
      End
      Begin PaneConfiguration = 13
         NumPanes = 1
         Configuration = "(V (4))"
      End
      Begin PaneConfiguration = 14
         NumPanes = 1
         Configuration = "(V (2))"
      End
      ActivePaneConfig = 0
   End
   Begin DiagramPane = 
      Begin Origin = 
         Top = 0
         Left = 0
      End
      Begin Tables = 
         Begin Table = "p"
            Begin Extent = 
               Top = 6
               Left = 42
               Bottom = 148
               Right = 224
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "r"
            Begin Extent = 
               Top = 6
               Left = 266
               Bottom = 148
               Right = 448
            End
            DisplayFlags = 280
            TopColumn = 0
         End
      End
   End
   Begin SQLPane = 
   End
   Begin DataPane = 
      Begin ParameterDefaults = ""
      End
      Begin ColumnWidths = 9
         Width = 284
         Width = 1358
         Width = 3070
         Width = 2581
         Width = 1535
         Width = 1277
         Width = 1358
         Width = 1358
         Width = 1358
      End
   End
   Begin CriteriaPane = 
      Begin ColumnWidths = 11
         Column = 1440
         Alias = 900
         Table = 1170
         Output = 720
         Append = 1400
         NewValue = 1170
         SortType = 1350
         SortOrder = 1410
         GroupBy = 1350
         Filter = 1350
         Or = 1350
         Or = 1350
         Or = 1350
      End
   End
End
' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'VIEW',@level1name=N'itog_summa_prodazh'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_DiagramPaneCount', @value=1 , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'VIEW',@level1name=N'itog_summa_prodazh'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_DiagramPane1', @value=N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[19] 4[14] 2[6] 3) )"
      End
      Begin PaneConfiguration = 1
         NumPanes = 3
         Configuration = "(H (1 [50] 4 [25] 3))"
      End
      Begin PaneConfiguration = 2
         NumPanes = 3
         Configuration = "(H (1 [50] 2 [25] 3))"
      End
      Begin PaneConfiguration = 3
         NumPanes = 3
         Configuration = "(H (4 [30] 2 [40] 3))"
      End
      Begin PaneConfiguration = 4
         NumPanes = 2
         Configuration = "(H (1 [56] 3))"
      End
      Begin PaneConfiguration = 5
         NumPanes = 2
         Configuration = "(H (2 [66] 3))"
      End
      Begin PaneConfiguration = 6
         NumPanes = 2
         Configuration = "(H (4 [50] 3))"
      End
      Begin PaneConfiguration = 7
         NumPanes = 1
         Configuration = "(V (3))"
      End
      Begin PaneConfiguration = 8
         NumPanes = 3
         Configuration = "(H (1[56] 4[18] 2) )"
      End
      Begin PaneConfiguration = 9
         NumPanes = 2
         Configuration = "(H (1 [75] 4))"
      End
      Begin PaneConfiguration = 10
         NumPanes = 2
         Configuration = "(H (1[66] 2) )"
      End
      Begin PaneConfiguration = 11
         NumPanes = 2
         Configuration = "(H (4 [60] 2))"
      End
      Begin PaneConfiguration = 12
         NumPanes = 1
         Configuration = "(H (1) )"
      End
      Begin PaneConfiguration = 13
         NumPanes = 1
         Configuration = "(V (4))"
      End
      Begin PaneConfiguration = 14
         NumPanes = 1
         Configuration = "(V (2))"
      End
      ActivePaneConfig = 0
   End
   Begin DiagramPane = 
      Begin Origin = 
         Top = 0
         Left = 0
      End
      Begin Tables = 
         Begin Table = "Prodazhi"
            Begin Extent = 
               Top = 6
               Left = 42
               Bottom = 148
               Right = 240
            End
            DisplayFlags = 280
            TopColumn = 0
         End
      End
   End
   Begin SQLPane = 
   End
   Begin DataPane = 
      Begin ParameterDefaults = ""
      End
      Begin ColumnWidths = 9
         Width = 284
         Width = 1358
         Width = 1358
         Width = 1358
         Width = 1358
         Width = 1358
         Width = 1358
         Width = 1358
         Width = 1358
      End
   End
   Begin CriteriaPane = 
      Begin ColumnWidths = 12
         Column = 1440
         Alias = 897
         Table = 1168
         Output = 720
         Append = 1400
         NewValue = 1170
         SortType = 1345
         SortOrder = 1413
         GroupBy = 1350
         Filter = 1345
         Or = 1350
         Or = 1350
         Or = 1350
      End
   End
End
' , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'VIEW',@level1name=N'summa_po_lgotam'
GO
EXEC sys.sp_addextendedproperty @name=N'MS_DiagramPaneCount', @value=1 , @level0type=N'SCHEMA',@level0name=N'dbo', @level1type=N'VIEW',@level1name=N'summa_po_lgotam'
GO
USE [master]
GO
ALTER DATABASE [ZheleznodorozhniyVokzal] SET  READ_WRITE 
GO
