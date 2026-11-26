-- Landed extracts. Quantities stay text until staging casts them.
-- The MDM crosswalk export deliberately omits legacy item 88102.

CREATE TABLE MFG_DG_DEMO.RAW.ERP_ITEM_MASTER (
    plant_code VARCHAR,
    plant_name VARCHAR,
    item_no VARCHAR,
    item_desc VARCHAR,
    base_uom VARCHAR
);

INSERT INTO MFG_DG_DEMO.RAW.ERP_ITEM_MASTER (
    plant_code, plant_name, item_no, item_desc, base_uom
)
VALUES
    ('AUS', 'Austin', '44018', 'Gear pump 1 in rev C', 'EA'),
    ('CLE', 'Cleveland', '44018-CS', 'Gear pump 1 in rev C, case', 'CS'),
    ('LEG', 'Legacy', '88102', 'GP100', 'EA');

CREATE TABLE MFG_DG_DEMO.RAW.ERP_SALES_ORDER_LINE (
    order_no VARCHAR,
    line_no VARCHAR,
    plant_code VARCHAR,
    item_no VARCHAR,
    order_qty VARCHAR,
    order_uom VARCHAR,
    order_status VARCHAR
);

INSERT INTO MFG_DG_DEMO.RAW.ERP_SALES_ORDER_LINE (
    order_no, line_no, plant_code, item_no, order_qty, order_uom, order_status
)
VALUES
    ('SO-1001', '1', 'AUS', '44018', '10', 'EA', 'OPEN'),
    ('SO-1008', '1', 'CLE', '44018-CS', '3', 'CS', 'OPEN'),
    ('SO-1014', '1', 'LEG', '88102', '5', 'EA', 'OPEN');

CREATE TABLE MFG_DG_DEMO.RAW.ERP_INVENTORY_SNAPSHOT (
    snapshot_date VARCHAR,
    plant_code VARCHAR,
    item_no VARCHAR,
    on_hand_qty VARCHAR,
    qty_uom VARCHAR,
    stock_status VARCHAR
);

INSERT INTO MFG_DG_DEMO.RAW.ERP_INVENTORY_SNAPSHOT (
    snapshot_date, plant_code, item_no, on_hand_qty, qty_uom, stock_status
)
VALUES
    ('2026-11-01', 'AUS', '44018', '8', 'EA', 'AVAILABLE'),
    ('2026-11-01', 'CLE', '44018-CS', '2', 'CS', 'AVAILABLE'),
    ('2026-11-01', 'LEG', '88102', '20', 'EA', 'QA_HOLD');

CREATE TABLE MFG_DG_DEMO.RAW.SUPPLIER_PART (
    supplier_code VARCHAR,
    vendor_part_no VARCHAR,
    part_desc VARCHAR,
    order_uom VARCHAR
);

INSERT INTO MFG_DG_DEMO.RAW.SUPPLIER_PART (
    supplier_code, vendor_part_no, part_desc, order_uom
)
VALUES
    ('ACME', 'ACME-77', 'ACME gear pump 1 in', 'EA');

CREATE TABLE MFG_DG_DEMO.RAW.PO_RECEIPT (
    po_no VARCHAR,
    supplier_code VARCHAR,
    vendor_part_no VARCHAR,
    receipt_qty VARCHAR,
    receipt_uom VARCHAR,
    putaway_status VARCHAR,
    putaway_plant_code VARCHAR,
    putaway_item_no VARCHAR,
    putaway_qty VARCHAR,
    putaway_uom VARCHAR
);

INSERT INTO MFG_DG_DEMO.RAW.PO_RECEIPT (
    po_no,
    supplier_code,
    vendor_part_no,
    receipt_qty,
    receipt_uom,
    putaway_status,
    putaway_plant_code,
    putaway_item_no,
    putaway_qty,
    putaway_uom
)
VALUES
    ('PO-550', 'ACME', 'ACME-77', '16', 'EA', 'PUT_AWAY', 'CLE', '44018-CS', '4', 'CS'),
    ('PO-551', 'ACME', 'ACME-77', '4', 'EA', 'RECEIVED_NOT_PUT_AWAY', NULL, NULL, NULL, NULL);

CREATE TABLE MFG_DG_DEMO.RAW.MDM_GOLDEN_PRODUCT_EXPORT (
    golden_item_id VARCHAR,
    product_name VARCHAR,
    revision VARCHAR
);

INSERT INTO MFG_DG_DEMO.RAW.MDM_GOLDEN_PRODUCT_EXPORT (
    golden_item_id, product_name, revision
)
VALUES
    ('GP-10042', 'Gear pump 1 in', 'C');

CREATE TABLE MFG_DG_DEMO.RAW.MDM_PRODUCT_XREF_EXPORT (
    source_system VARCHAR,
    source_item_no VARCHAR,
    golden_item_id VARCHAR,
    match_status VARCHAR
);

INSERT INTO MFG_DG_DEMO.RAW.MDM_PRODUCT_XREF_EXPORT (
    source_system, source_item_no, golden_item_id, match_status
)
VALUES
    ('ERP', '44018', 'GP-10042', 'APPROVED'),
    ('ERP', '44018-CS', 'GP-10042', 'APPROVED'),
    ('SUPPLIER', 'ACME-77', 'GP-10042', 'APPROVED');

CREATE TABLE MFG_DG_DEMO.RAW.MDM_UOM_CONVERSION_EXPORT (
    from_uom VARCHAR,
    to_uom VARCHAR,
    conversion_factor VARCHAR
);

INSERT INTO MFG_DG_DEMO.RAW.MDM_UOM_CONVERSION_EXPORT (
    from_uom, to_uom, conversion_factor
)
VALUES
    ('EA', 'EA', '1'),
    ('CS', 'EA', '4');
