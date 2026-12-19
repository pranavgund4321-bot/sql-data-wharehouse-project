----Creating a database fro our project with the schemas which will be our three layers bronz, silver, and gold


USE master;
GO

-- Drop and recreate the 'DataWarehouseAnalytics' database
IF EXISTS (SELECT 1 FROM sys.databases WHERE name = 'DataWarehouse')
BEGIN
    ALTER DATABASE DataWarehouseAnalytics SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE DataWarehouse;
END;
GO

-- Create the 'DataWarehouse' database
CREATE DATABASE DataWarehouse;
GO

USE DataWarehouse;
GO

-- Create Schemas

CREATE SCHEMA gold;
GO

CREATE SCHEMA bronze;
GO

CREATE SCHEMA silver;
GO


---Creating tables bulk laoding all the information and creating a stored procedure so we dont have to repeate this everytime ---
EXEC bronze.load_bronze

    CREATE OR ALTER PROCEDURE bronze.load_bronze AS
    BEGIN
        DECLARE @start_time DATETIME, @end_time DATETIME, @batch_start_time DATETIME, @batch_end_time DATETIME;
        BEGIN TRY 
            SET @batch_start_time = GETDATE();
            PRINT '========================================';
            PRINT 'LOADING BRONZE LAYER';
            PRINT '========================================';
    
            PRINT '--------------------------------------';
            PRINT 'LOADING FINAL DATA';
            PRINT '--------------------------------------';

            SET @start_time = GETDATE();
            IF OBJECT_ID('bronze.final_edited_data','U') IS NOT NULL
              DROP TABLE bronze.final_edited_data;
            CREATE TABLE bronze.final_edited_data(
             lat FLOAT,
             lon FLOAT,
             event_only_date DATE,
             event_only_id INT,
             lable INT,);

            TRUNCATE TABLE bronze.final_edited_data;
            BULK INSERT bronze.final_edited_data
            FROM 'C:\Users\pramo\OneDrive\Documents\Data whearehouse\final_edited_data.csv'
            WITH(
                FIRSTROW = 2,
                FIELDTERMINATOR = ',',
                TABLOCK
                );
                SET @end_time = GETDATE();
                PRINT '>> Load Duration: ' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR) +   ' SECONDS';
                PRINT '>>------------';

            SET @start_time = GETDATE();
            PRINT'-----------------------------------------';
            PRINT'LOADING LANDSLIDE CHUNK 4';
            PRINT'-----------------------------------------';
           
            IF OBJECT_ID('bronze.Landslide_UTC_Chunk_4','U') IS NOT NULL
              DROP TABLE bronze.Landslide_UTC_Chunk_4
            CREATE TABLE bronze.Landslide_UTC_Chunk_4 (
                index_table NVARCHAR(50),
                event_date DATETIME2,
                event_date_utc DATETIME2,
                event_id INT,
                event_only_date DATE,
                event_only_time TIME,
                low_accuraccy NVARCHAR(20),
                source_link NVARCHAR(1000),
                source_name NVARCHAR(255),
                geo NVARCHAR(500)
            );
        
            PRINT'>> Truncating Table Landslide_UTC_Chunk_4'; 
            TRUNCATE TABLE bronze.Landslide_UTC_Chunk_4

            PRINT '>> INSERTING TABLE: bronze.Landslide_UTC_Chunk_4';
            BULK INSERT bronze.Landslide_UTC_Chunk_4
            FROM 'C:\Users\pramo\OneDrive\Documents\SIH_data cleaning\Landslide_UTC_Chunk_4.csv'
            WITH (
                FIRSTROW = 2,
                FIELDTERMINATOR = ',',
                ROWTERMINATOR = '0x0a',
                TABLOCK
            );
            SET @end_time = GETDATE();
            PRINT '>> Load Duration: ' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR) + ' SECONDS';
            PRINT '>>------------';
           
            PRINT'--------------------------------------------';
            PRINT'NER LANDSLIDE INVENTORY';
            PRINT'--------------------------------------------';

            SET @start_time = GETDATE();
            IF OBJECT_ID('bronze.NER_Landslide_Inventory_Filtered','U') IS NOT NULL
              DROP TABLE bronze.NER_Landslide_Inventory_Filtered
            CREATE TABLE bronze.NER_Landslide_Inventory_Filtered (
                NER_State NVARCHAR(100),
                event_date DATETIME2,
                latitude FLOAT,
                longitude FLOAT,

                usable_for_spatial_join NVARCHAR(10),
                usable_for_temporal_join NVARCHAR(10),

                Event_Date_Parsed DATETIME2,
                source_name NVARCHAR(255),
                source_link NVARCHAR(1000),
                event_id INT,
                event_time FLOAT,
                event_title NVARCHAR(500),
                event_description NVARCHAR(MAX),
                location_description NVARCHAR(500),
                location_accuracy NVARCHAR(100),
                landslide_category NVARCHAR(100),
                landslide_trigger NVARCHAR(100),
                landslide_size NVARCHAR(100),
                landslide_setting NVARCHAR(100),
                fatality_count FLOAT,
                injury_count FLOAT,
                storm_name NVARCHAR(255),
                photo_link NVARCHAR(1000),
                notes NVARCHAR(MAX),
                event_import_source NVARCHAR(255),
                event_import_id FLOAT,
                country_name NVARCHAR(100),
                country_code NVARCHAR(20),
                admin_division_name NVARCHAR(255),
                admin_division_population FLOAT,
                gazeteer_closest_point NVARCHAR(255),
                gazeteer_distance FLOAT,
                submitted_date DATETIME2,
                created_date DATETIME2,
                last_edited_date DATETIME2
            );
            PRINT'>>TRUNCATING TABLE:bronze.NER_Landslide_Inventory_Filtered';
            TRUNCATE TABLE bronze.NER_Landslide_Inventory_Filtered

            PRINT'>>INSERTING TABLE:bronze.NER_Landslide_Inventory_Filtered';
            BULK INSERT bronze.NER_Landslide_Inventory_Filtered
            FROM 'C:\Users\pramo\OneDrive\Documents\Data whearehouse\NER_Landslide_Inventory_Filtered.csv'
            WITH (
                FORMAT = 'CSV',
                FIRSTROW = 2,
                FIELDQUOTE = '"',
                TABLOCK,
                ROWTERMINATOR = '0x0a'
            );
            SET @end_time = GETDATE();
            PRINT '>> Load Duration: ' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR) +  ' SECONDS';
            PRINT '>>------------';

            DROP TABLE IF EXISTS bronze.landslide_positive_negative_combined;

            SET @start_time = GETDATE();
            CREATE TABLE bronze.landslide_positive_negative_combined (
                lat FLOAT,
                lon FLOAT,
                event_only_date DATE,
                event_id INT,
                label INT
            );

            TRUNCATE TABLE bronze.landslide_positive_negative_combined

            BULK INSERT bronze.landslide_positive_negative_combined
            FROM 'C:\Users\pramo\OneDrive\Documents\SIH_data cleaning\landslide_positive_negative_combined.csv'
            WITH (
                FORMAT = 'CSV',
                FIRSTROW = 2,
                FIELDQUOTE = '"',
                FIELDTERMINATOR = ',',
                ROWTERMINATOR = '0x0a',
                TABLOCK
            );
            SET @end_time = GETDATE();
            PRINT '>> Load Duration: ' + CAST(DATEDIFF(second,@start_time,@end_time)AS NVARCHAR) +  ' SECONDS';
            PRINT '>>------------';

            SET @batch_end_time = GETDATE();
            PRINT '===============================';
            PRINT 'LOADING BRONZE LAYER IS COMPLETED';
            PRINT '  - TOTAL TIME DURATION: ' + CAST(DATEDIFF(SECOND,@batch_start_time,@batch_end_time) AS NVARCHAR) + ' SECONDS';
            PRINT '===============================';
           END TRY
           BEGIN CATCH
           PRINT'=======================================';
           PRINT'ERROR OCCURED DURING LOADING BRONZE LAYER';
           PRINT'ERROR MESSAGE' + ERROR_MESSAGE();
           PRINT'ERROR MESSAGE' + CAST(ERROR_STATE() AS NVARCHAR(500));
           PRINT'=======================================';
       
           END CATCH
    END

