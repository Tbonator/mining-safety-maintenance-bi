-- README analysis: accident reports use occurrence dates; national rates use calendar years.
-- Re-run after refreshing the warehouse. 2026 is incomplete in the reviewed extract.
BEGIN TRANSACTION READ ONLY;

SELECT 'period_summary' AS analysis, json_agg(t) AS results FROM (
    SELECT CASE WHEN accident_date < DATE '2026-01-01' THEN '2015-2025' ELSE '2026 YTD' END AS period,
        count(*) AS reports,
        count(*) FILTER (WHERE is_injury) AS injuries,
        count(*) FILTER (WHERE is_fatal) AS fatalities,
        sum(days_lost) AS days_lost,
        count(*) FILTER (WHERE NOT is_equipment_recorded) AS equipment_missing,
        count(*) FILTER (WHERE is_fatal AND is_equipment_recorded) AS recorded_equipment_fatalities,
        count(*) FILTER (WHERE is_fatal AND is_equipment_recorded AND is_mobile_equipment) AS mobile_equipment_fatalities,
        count(*) FILTER (WHERE is_injury AND mine_experience_band = 'Under 1 year') AS new_worker_injuries,
        count(*) FILTER (WHERE is_injury AND mine_experience_band = 'Not recorded') AS experience_missing_injuries
    FROM marts.fct_accidents WHERE accident_date >= DATE '2015-01-01'
    GROUP BY 1 ORDER BY 1
) t;

SELECT 'equipment_2015_2025' AS analysis, json_agg(t) AS results FROM (
    SELECT equipment_group, count(*) AS reports,
        count(*) FILTER (WHERE is_fatal) AS fatalities,
        count(*) FILTER (WHERE is_injury) AS injuries,
        sum(days_lost) AS days_lost,
        round(count(*) FILTER (WHERE is_fatal) * 1000.0 / count(*), 2) AS fatalities_per_1000_reports
    FROM marts.fct_accidents
    WHERE accident_date >= DATE '2015-01-01' AND accident_date < DATE '2026-01-01'
    GROUP BY 1 ORDER BY fatalities DESC, reports DESC
) t;

SELECT 'national_by_year' AS analysis, json_agg(t) AS results FROM (
    SELECT calendar_year, count(*) AS quarters, sum(accident_count) AS reports,
        sum(injury_count) AS injuries, sum(fatality_count) AS fatalities,
        sum(total_hours_worked) AS hours,
        round(sum(injury_count) * 200000.0 / nullif(sum(total_hours_worked), 0), 4) AS all_injury_rate,
        sum(days_lost) AS days_lost
    FROM marts.fct_national_quarter_safety WHERE calendar_year >= 2015
    GROUP BY 1 ORDER BY 1
) t;

SELECT 'experience_2015_2025' AS analysis, json_agg(t) AS results FROM (
    SELECT mine_experience_band, count(*) FILTER (WHERE is_injury) AS injuries,
        count(*) FILTER (WHERE is_fatal) AS fatalities, sum(days_lost) AS days_lost
    FROM marts.fct_accidents
    WHERE accident_date >= DATE '2015-01-01' AND accident_date < DATE '2026-01-01'
    GROUP BY 1 ORDER BY injuries DESC
) t;

SELECT 'classification_2015_2025' AS analysis, json_agg(t) AS results FROM (
    SELECT classification, count(*) FILTER (WHERE is_injury) AS injuries,
        count(*) FILTER (WHERE is_fatal) AS fatalities, sum(days_lost) AS days_lost
    FROM marts.fct_accidents
    WHERE accident_date >= DATE '2015-01-01' AND accident_date < DATE '2026-01-01'
    GROUP BY 1 ORDER BY injuries DESC LIMIT 8
) t;

SELECT 'mine_type_2015_2025' AS analysis, json_agg(t) AS results FROM (
    SELECT m.mine_type, sum(f.operator_injury_count) AS operator_injuries,
        sum(f.hours_worked) AS operator_hours,
        round(sum(f.operator_injury_count) * 200000.0 / nullif(sum(f.hours_worked), 0), 4) AS operator_injury_rate,
        count(*) FILTER (WHERE f.operator_injury_count > 0 AND f.hours_worked <= 0) AS injury_quarters_without_positive_hours
    FROM marts.fct_mine_quarter_safety f JOIN marts.dim_mine m USING (mine_id)
    WHERE f.calendar_year BETWEEN 2015 AND 2025
    GROUP BY 1 ORDER BY operator_injury_rate DESC NULLS LAST
) t;

SELECT 'data_quality' AS analysis, json_build_object(
    'first_accident', (SELECT min(accident_date) FROM marts.fct_accidents),
    'latest_accident', (SELECT max(accident_date) FROM marts.fct_accidents),
    'all_reports', (SELECT count(*) FROM marts.fct_accidents),
    'operating_mines', (SELECT count(*) FROM marts.dim_mine WHERE mine_status_group = 'Operating'),
    'operating_mines_mappable', (SELECT count(*) FROM marts.dim_mine WHERE mine_status_group = 'Operating' AND is_valid_location),
    'last_success_utc', (SELECT max(logged_at) FROM etl.run_log WHERE status = 'success')
) AS results;

ROLLBACK;
