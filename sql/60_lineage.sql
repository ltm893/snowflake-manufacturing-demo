-- Column paths the SQL actually implements. Explicit edges, because a trial account
-- does not need native lineage to defend a published number.

INSERT INTO MFG_DG_DEMO.GOV.LINEAGE_EDGE (
    path_name, step_no, from_object, from_column, to_object, to_column, rule_type, rule_text
)
VALUES
    ('DEMAND_EA', 1, 'RAW.ERP_SALES_ORDER_LINE', 'ORDER_QTY', 'STG.ERP_SALES_ORDER_LINE', 'ORDER_QTY', 'PROJECT', 'Cast the extract to a number. Grain stays the order line.'),
    ('DEMAND_EA', 2, 'RAW.ERP_SALES_ORDER_LINE', 'ORDER_UOM', 'STG.ERP_SALES_ORDER_LINE', 'ORDER_UOM', 'PROJECT', 'Cast the unit of measure.'),
    ('DEMAND_EA', 3, 'STG.ERP_SALES_ORDER_LINE', 'ITEM_NO', 'EDW.FACT_ORDER_LINE', 'GOLDEN_ITEM_ID', 'TRANSFORM', 'Approved MDM crosswalk. Unmatched items keep a null golden id.'),
    ('DEMAND_EA', 4, 'STG.ERP_SALES_ORDER_LINE', 'ORDER_QTY', 'EDW.FACT_ORDER_LINE', 'QTY_EA', 'TRANSFORM', 'Multiply by the MDM factor that converts the source unit to eaches.'),
    ('DEMAND_EA', 5, 'EDW.FACT_ORDER_LINE', 'QTY_EA', 'RPT.PRODUCT_POSITION', 'DEMAND_EA', 'FILTER', 'Publish the sum only where golden item id is not null.'),

    ('AVAILABLE_EA', 1, 'RAW.ERP_INVENTORY_SNAPSHOT', 'ON_HAND_QTY', 'STG.ERP_INVENTORY_SNAPSHOT', 'ON_HAND_QTY', 'PROJECT', 'Cast the extract to a number.'),
    ('AVAILABLE_EA', 2, 'RAW.ERP_INVENTORY_SNAPSHOT', 'QTY_UOM', 'STG.ERP_INVENTORY_SNAPSHOT', 'QTY_UOM', 'PROJECT', 'Cast the unit of measure.'),
    ('AVAILABLE_EA', 3, 'RAW.ERP_INVENTORY_SNAPSHOT', 'STOCK_STATUS', 'EDW.FACT_INVENTORY_SNAPSHOT', 'STOCK_STATUS', 'PROJECT', 'Keep QA hold on the fact.'),
    ('AVAILABLE_EA', 4, 'STG.ERP_INVENTORY_SNAPSHOT', 'ITEM_NO', 'EDW.FACT_INVENTORY_SNAPSHOT', 'GOLDEN_ITEM_ID', 'TRANSFORM', 'Approved MDM crosswalk. Unmatched items keep a null golden id.'),
    ('AVAILABLE_EA', 5, 'STG.ERP_INVENTORY_SNAPSHOT', 'ON_HAND_QTY', 'EDW.FACT_INVENTORY_SNAPSHOT', 'QTY_EA', 'TRANSFORM', 'Multiply by the MDM factor that converts the source unit to eaches.'),
    ('AVAILABLE_EA', 6, 'EDW.FACT_INVENTORY_SNAPSHOT', 'QTY_EA', 'RPT.PRODUCT_POSITION', 'AVAILABLE_EA', 'FILTER', 'Golden item id is not null.'),
    ('AVAILABLE_EA', 7, 'EDW.FACT_INVENTORY_SNAPSHOT', 'STOCK_STATUS', 'RPT.PRODUCT_POSITION', 'AVAILABLE_EA', 'FILTER', 'Stock status is AVAILABLE. QA hold stays on the fact and is excluded from this measure.'),

    ('RECEIVED_EA', 1, 'RAW.PO_RECEIPT', 'RECEIPT_QTY', 'STG.PO_RECEIPT', 'RECEIPT_QTY', 'PROJECT', 'Cast the extract to a number.'),
    ('RECEIVED_EA', 2, 'STG.PO_RECEIPT', 'VENDOR_PART_NO', 'EDW.FACT_RECEIPT', 'GOLDEN_ITEM_ID', 'TRANSFORM', 'Approved supplier-part crosswalk.'),
    ('RECEIVED_EA', 3, 'STG.PO_RECEIPT', 'RECEIPT_QTY', 'EDW.FACT_RECEIPT', 'RECEIPT_QTY_EA', 'TRANSFORM', 'Multiply by the MDM factor that converts the source unit to eaches.'),
    ('RECEIVED_EA', 4, 'EDW.FACT_RECEIPT', 'RECEIPT_QTY_EA', 'RPT.PRODUCT_POSITION', 'RECEIVED_EA', 'FILTER', 'Golden item id is not null.'),

    ('PUTAWAY_EA', 1, 'RAW.PO_RECEIPT', 'PUTAWAY_QTY', 'STG.PO_RECEIPT', 'PUTAWAY_QTY', 'PROJECT', 'Cast putaway quantity. Null when the receipt is not on the shelf.'),
    ('PUTAWAY_EA', 2, 'STG.PO_RECEIPT', 'PUTAWAY_QTY', 'EDW.FACT_RECEIPT', 'PUTAWAY_QTY_EA', 'TRANSFORM', 'Multiply by the MDM factor for the putaway unit.'),
    ('PUTAWAY_EA', 3, 'EDW.FACT_RECEIPT', 'PUTAWAY_QTY_EA', 'RPT.PRODUCT_POSITION', 'PUTAWAY_EA', 'FILTER', 'Count the quantity only when putaway status is PUT_AWAY.'),
    ('PUTAWAY_EA', 4, 'RPT.PRODUCT_POSITION', 'RECEIVED_EA', 'RPT.PRODUCT_POSITION', 'RECEIPT_GAP_EA', 'TRANSFORM', 'Received eaches minus putaway eaches. A gap on a matched receipt is timing.');
