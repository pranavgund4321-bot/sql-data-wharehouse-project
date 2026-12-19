
---------------------------------------------------------------------------------
-- 3. GOLD LAYER: Analytical Aggregations & Reporting Views
---------------------------------------------------------------------------------
CREATE OR ALTER VIEW gold.vw_landslide_summary AS
SELECT
    state_name,
    landslide_category,
    landslide_trigger,
    COUNT(event_id) AS total_events,
    SUM(fatality_count) AS total_fatalities,
    SUM(injury_count) AS total_injuries
FROM silver.landslide_inventory
GROUP BY state_name, landslide_category, landslide_trigger;
GO

PRINT 'Data Warehouse Architecture Scripts Successfully Created!';
