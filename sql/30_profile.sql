-- Profile staging. Violation count is metric_value. Zero violations pass.
-- The crosswalk check reads the MDM export, which still omits 88102.

INSERT INTO MFG_DG_DEMO.GOV.PROFILE_RESULT (
    check_name, source_object, metric_value, detail, status
)
SELECT
    check_name,
    source_object,
    metric_value,
    detail,
    IFF(metric_value = 0, 'PASS', 'FAIL') AS status
FROM (
    SELECT
        'Null keys' AS check_name,
        'STG.ERP_ITEM_MASTER.ITEM_NO' AS source_object,
        COUNT_IF(item_no IS NULL) AS metric_value,
        CAST(NULL AS VARCHAR) AS detail
    FROM MFG_DG_DEMO.STG.ERP_ITEM_MASTER

    UNION ALL

    SELECT
        'Null keys',
        'STG.ERP_SALES_ORDER_LINE.ORDER_NO',
        COUNT_IF(order_no IS NULL),
        CAST(NULL AS VARCHAR)
    FROM MFG_DG_DEMO.STG.ERP_SALES_ORDER_LINE

    UNION ALL

    SELECT
        'Null keys',
        'STG.ERP_SALES_ORDER_LINE.ITEM_NO',
        COUNT_IF(item_no IS NULL),
        CAST(NULL AS VARCHAR)
    FROM MFG_DG_DEMO.STG.ERP_SALES_ORDER_LINE

    UNION ALL

    SELECT
        'Null keys',
        'STG.ERP_INVENTORY_SNAPSHOT.ITEM_NO',
        COUNT_IF(item_no IS NULL),
        CAST(NULL AS VARCHAR)
    FROM MFG_DG_DEMO.STG.ERP_INVENTORY_SNAPSHOT

    UNION ALL

    SELECT
        'Null keys',
        'STG.SUPPLIER_PART.VENDOR_PART_NO',
        COUNT_IF(vendor_part_no IS NULL),
        CAST(NULL AS VARCHAR)
    FROM MFG_DG_DEMO.STG.SUPPLIER_PART

    UNION ALL

    SELECT
        'Null keys',
        'STG.PO_RECEIPT.PO_NO',
        COUNT_IF(po_no IS NULL),
        CAST(NULL AS VARCHAR)
    FROM MFG_DG_DEMO.STG.PO_RECEIPT

    UNION ALL

    SELECT
        'Unit of measure domain',
        'STG',
        (
            SELECT COUNT(*)
            FROM (
                SELECT base_uom AS uom FROM MFG_DG_DEMO.STG.ERP_ITEM_MASTER
                UNION ALL
                SELECT order_uom FROM MFG_DG_DEMO.STG.ERP_SALES_ORDER_LINE
                UNION ALL
                SELECT qty_uom FROM MFG_DG_DEMO.STG.ERP_INVENTORY_SNAPSHOT
                UNION ALL
                SELECT order_uom FROM MFG_DG_DEMO.STG.SUPPLIER_PART
                UNION ALL
                SELECT receipt_uom FROM MFG_DG_DEMO.STG.PO_RECEIPT
                UNION ALL
                SELECT putaway_uom FROM MFG_DG_DEMO.STG.PO_RECEIPT WHERE putaway_uom IS NOT NULL
            ) observed
            WHERE uom NOT IN ('EA', 'CS')
        ),
        (
            SELECT LISTAGG(uom, ', ') WITHIN GROUP (ORDER BY uom)
            FROM (
                SELECT DISTINCT base_uom AS uom FROM MFG_DG_DEMO.STG.ERP_ITEM_MASTER
                UNION
                SELECT order_uom FROM MFG_DG_DEMO.STG.ERP_SALES_ORDER_LINE
                UNION
                SELECT qty_uom FROM MFG_DG_DEMO.STG.ERP_INVENTORY_SNAPSHOT
                UNION
                SELECT order_uom FROM MFG_DG_DEMO.STG.SUPPLIER_PART
                UNION
                SELECT receipt_uom FROM MFG_DG_DEMO.STG.PO_RECEIPT
                UNION
                SELECT putaway_uom FROM MFG_DG_DEMO.STG.PO_RECEIPT WHERE putaway_uom IS NOT NULL
            ) distinct_uom
        )

    UNION ALL

    SELECT
        'Item and plant uniqueness',
        'STG.ERP_ITEM_MASTER',
        COUNT(*) - COUNT(DISTINCT plant_code || '|' || item_no),
        CAST(NULL AS VARCHAR)
    FROM MFG_DG_DEMO.STG.ERP_ITEM_MASTER

    UNION ALL

    SELECT
        'Stock status domain',
        'STG.ERP_INVENTORY_SNAPSHOT',
        COUNT_IF(stock_status NOT IN ('AVAILABLE', 'QA_HOLD')),
        (
            SELECT LISTAGG(stock_status, ', ') WITHIN GROUP (ORDER BY stock_status)
            FROM (
                SELECT DISTINCT stock_status
                FROM MFG_DG_DEMO.STG.ERP_INVENTORY_SNAPSHOT
            ) distinct_status
        )
    FROM MFG_DG_DEMO.STG.ERP_INVENTORY_SNAPSHOT

    UNION ALL

    SELECT
        'Order items missing from item master',
        'STG.ERP_SALES_ORDER_LINE',
        COUNT(*),
        CAST(NULL AS VARCHAR)
    FROM MFG_DG_DEMO.STG.ERP_SALES_ORDER_LINE AS orders
    LEFT JOIN MFG_DG_DEMO.STG.ERP_ITEM_MASTER AS items
        ON items.plant_code = orders.plant_code
       AND items.item_no = orders.item_no
    WHERE items.item_no IS NULL

    UNION ALL

    SELECT
        'Source keys missing from crosswalk',
        'STG.ERP_ITEM_MASTER',
        COUNT(*),
        LISTAGG(items.item_no, ', ') WITHIN GROUP (ORDER BY items.item_no)
    FROM MFG_DG_DEMO.STG.ERP_ITEM_MASTER AS items
    LEFT JOIN MFG_DG_DEMO.STG.MDM_PRODUCT_XREF_EXPORT AS xref
        ON xref.source_system = 'ERP'
       AND xref.source_item_no = items.item_no
       AND xref.match_status = 'APPROVED'
    WHERE xref.golden_item_id IS NULL
) profiled;
