-- Fail the deploy when the warehouse drifts from docs/tie-out.md.
-- TO_NUMBER rejects the failure text, so snow sql exits non-zero.

WITH edw AS (
    SELECT
        (
            SELECT COALESCE(SUM(qty_ea), 0)
            FROM MFG_DG_DEMO.EDW.FACT_ORDER_LINE
            WHERE golden_item_id IS NOT NULL
        ) AS demand_ea,
        (
            SELECT COALESCE(SUM(qty_ea), 0)
            FROM MFG_DG_DEMO.EDW.FACT_INVENTORY_SNAPSHOT
            WHERE golden_item_id IS NOT NULL
              AND stock_status = 'AVAILABLE'
        ) AS available_ea,
        (
            SELECT COALESCE(SUM(receipt_qty_ea), 0)
            FROM MFG_DG_DEMO.EDW.FACT_RECEIPT
            WHERE golden_item_id IS NOT NULL
        ) AS received_ea,
        (
            SELECT COALESCE(SUM(IFF(putaway_status = 'PUT_AWAY', putaway_qty_ea, 0)), 0)
            FROM MFG_DG_DEMO.EDW.FACT_RECEIPT
            WHERE golden_item_id IS NOT NULL
        ) AS putaway_ea
),
expected AS (
    SELECT
        1 AS sort_order,
        'Product keys' AS check_name,
        '3 ERP items + 1 supplier part' AS raw_picture,
        '1 golden product, GP-10042' AS certified_result,
        'Legacy item 88102 has no approved crosswalk' AS residual
    UNION ALL
    SELECT
        2,
        'Open demand',
        '10 EA + 3 CS + 5 EA',
        '22 EA',
        '3 CS converts to 12 EA; the 5 EA on 88102 stays in the exception queue'
    UNION ALL
    SELECT
        3,
        'On-hand',
        '8 EA + 2 CS + 20 EA',
        '16 EA available',
        '2 CS converts to 8 EA; 20 EA is on QA hold and on the unmapped item'
    UNION ALL
    SELECT
        4,
        'Position',
        'Those raw piles cannot be subtracted',
        'Short 6 EA (22 − 16)',
        'The short uses only matched, converted, available quantity'
    UNION ALL
    SELECT
        5,
        'Inbound supply',
        '20 EA received from ACME-77',
        '16 EA put on the shelf',
        '4 EA received, not yet put away. That is timing, not a bad product map'
    UNION ALL
    SELECT
        6,
        'Report vs warehouse',
        '—',
        'Report total = EDW total',
        'Power BI, later, has to match this row'
),
failures AS (
    SELECT 'product position row' AS message
    WHERE (
        SELECT COUNT(*)
        FROM MFG_DG_DEMO.RPT.PRODUCT_POSITION
        WHERE golden_item_id = 'GP-10042'
          AND product_name = 'Gear pump 1 in'
          AND revision = 'C'
          AND demand_ea = 22
          AND available_ea = 16
          AND short_ea = 6
          AND received_ea = 20
          AND putaway_ea = 16
          AND receipt_gap_ea = 4
    ) <> 1

    UNION ALL

    SELECT 'report vs edw constants'
    FROM MFG_DG_DEMO.RPT.PRODUCT_POSITION AS rpt
    CROSS JOIN edw
    WHERE rpt.demand_ea IS DISTINCT FROM edw.demand_ea
       OR rpt.available_ea IS DISTINCT FROM edw.available_ea
       OR rpt.short_ea IS DISTINCT FROM (edw.demand_ea - edw.available_ea)
       OR rpt.received_ea IS DISTINCT FROM edw.received_ea
       OR rpt.putaway_ea IS DISTINCT FROM edw.putaway_ea
       OR rpt.receipt_gap_ea IS DISTINCT FROM (edw.received_ea - edw.putaway_ea)
       OR edw.demand_ea <> 22
       OR edw.available_ea <> 16
       OR edw.received_ea <> 20
       OR edw.putaway_ea <> 16

    UNION ALL

    SELECT 'exception queue'
    WHERE (
        SELECT COUNT(*)
        FROM MFG_DG_DEMO.RPT.EXCEPTION_QUEUE
        WHERE source_item_no = '88102'
          AND demand_ea = 5
          AND qa_hold_ea = 20
          AND reason_codes = 'NO_APPROVED_CROSSWALK, QA_HOLD'
    ) <> 1

    UNION ALL

    SELECT 'reconciliation row count'
    WHERE (SELECT COUNT(*) FROM MFG_DG_DEMO.GOV.RECONCILIATION) <> 6

    UNION ALL

    SELECT 'reconciliation ' || expected.check_name
    FROM expected
    LEFT JOIN MFG_DG_DEMO.GOV.RECONCILIATION AS actual
        ON actual.sort_order = expected.sort_order
    WHERE actual.check_name IS DISTINCT FROM expected.check_name
       OR actual.raw_picture IS DISTINCT FROM expected.raw_picture
       OR actual.certified_result IS DISTINCT FROM expected.certified_result
       OR actual.residual IS DISTINCT FROM expected.residual

    UNION ALL

    SELECT 'crosswalk profile'
    WHERE (
        SELECT COUNT(*)
        FROM MFG_DG_DEMO.GOV.PROFILE_RESULT
        WHERE check_name = 'Source keys missing from crosswalk'
          AND source_object = 'STG.ERP_ITEM_MASTER'
          AND metric_value = 1
          AND detail = '88102'
          AND status = 'FAIL'
    ) <> 1

    UNION ALL

    SELECT 'unexpected profile failure'
    WHERE EXISTS (
        SELECT 1
        FROM MFG_DG_DEMO.GOV.PROFILE_RESULT
        WHERE status <> 'PASS'
          AND check_name <> 'Source keys missing from crosswalk'
    )

    UNION ALL

    SELECT 'available quantity lineage edge'
    WHERE (
        SELECT COUNT(*)
        FROM MFG_DG_DEMO.GOV.LINEAGE_EDGE
        WHERE path_name = 'AVAILABLE_EA'
          AND step_no = 7
          AND rule_type = 'FILTER'
          AND from_column = 'STOCK_STATUS'
          AND to_column = 'AVAILABLE_EA'
    ) <> 1

    UNION ALL

    SELECT 'PO-550 putaway'
    WHERE (
        SELECT COUNT(*)
        FROM MFG_DG_DEMO.EDW.FACT_RECEIPT
        WHERE po_no = 'PO-550'
          AND golden_item_id = 'GP-10042'
          AND putaway_golden_item_id = 'GP-10042'
          AND receipt_qty_ea = 16
          AND putaway_qty_ea = 16
          AND putaway_status = 'PUT_AWAY'
    ) <> 1

    UNION ALL

    SELECT 'layer catalog'
    WHERE (SELECT COUNT(*) FROM MFG_DG_DEMO.GOV.LAYER_CATALOG) <> 6
)
SELECT TO_NUMBER(
    IFF(
        COUNT(*) = 0,
        '0',
        'assert failed: ' || LISTAGG(message, ' | ') WITHIN GROUP (ORDER BY message)
    )
) AS tie_out_assert
FROM failures;
