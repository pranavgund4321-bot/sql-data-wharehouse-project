CREATE OR ALTER PROCEDURE silver.load_silver
AS
BEGIN
    PRINT '========================================';
    PRINT 'LOADING SILVER LAYER (CLEANED & STANDARDIZED)';
    PRINT '========================================';

    -- Cleaned and deduplicated landslide inventory
    IF OBJECT_ID('silver.landslide_inventory','U') IS NOT NULL
        DROP TABLE silver.landslide_inventory;

    SELECT DISTINCT
        ISNULL(event_id, 0) AS event_id,
        COALESCE(Event_Date_Parsed, event_date, CAST(GETDATE() AS DATETIME2)) AS event_date,
        ISNULL(latitude, 0.0) AS latitude,
        ISNULL(longitude, 0.0) AS longitude,
        LTRIM(RTRIM(ISNULL(NER_State, 'Unknown'))) AS state_name,
        LTRIM(RTRIM(ISNULL(landslide_category, 'Unspecified'))) AS landslide_category,
        LTRIM(RTRIM(ISNULL(landslide_trigger, 'Unknown'))) AS landslide_trigger,
        LTRIM(RTRIM(ISNULL(landslide_size, 'Unknown'))) AS landslide_size,
        ISNULL(fatality_count, 0) AS fatality_count,
        ISNULL(injury_count, 0) AS injury_count,
        LTRIM(RTRIM(country_name)) AS country_name
    INTO silver.landslide_inventory
    FROM bronze.NER_Landslide_Inventory_Filtered;

    PRINT '>> silver.landslide_inventory loaded successfully.';
END;
GO
