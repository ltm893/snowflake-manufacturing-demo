-- Database, schemas, and the governance catalogs that are documentation rather than calculations.
-- Drops and recreates only MFG_DG_DEMO.

DROP DATABASE IF EXISTS MFG_DG_DEMO;
CREATE DATABASE MFG_DG_DEMO;

CREATE SCHEMA MFG_DG_DEMO.RAW;
CREATE SCHEMA MFG_DG_DEMO.STG;
CREATE SCHEMA MFG_DG_DEMO.MDM;
CREATE SCHEMA MFG_DG_DEMO.EDW;
CREATE SCHEMA MFG_DG_DEMO.RPT;
CREATE SCHEMA MFG_DG_DEMO.GOV;

CREATE TABLE MFG_DG_DEMO.GOV.LAYER_CATALOG (
    sort_order NUMBER(38, 0),
    layer_name VARCHAR,
    manufacturing_content VARCHAR,
    governance_question VARCHAR
);

CREATE TABLE MFG_DG_DEMO.GOV.DATA_MAPPING (
    source_object VARCHAR,
    source_field VARCHAR,
    business_term VARCHAR,
    mdm_attribute VARCHAR,
    edw_column VARCHAR,
    report_field VARCHAR
);

CREATE TABLE MFG_DG_DEMO.GOV.PROFILE_RESULT (
    check_name VARCHAR,
    source_object VARCHAR,
    metric_value NUMBER(38, 0),
    detail VARCHAR,
    status VARCHAR
);

CREATE TABLE MFG_DG_DEMO.GOV.DQ_EXCEPTION (
    source_object VARCHAR,
    source_record_key VARCHAR,
    source_item_no VARCHAR,
    qty_ea NUMBER(38, 0),
    stock_status VARCHAR,
    reason_code VARCHAR
);

CREATE TABLE MFG_DG_DEMO.GOV.LINEAGE_EDGE (
    path_name VARCHAR,
    step_no NUMBER(38, 0),
    from_object VARCHAR,
    from_column VARCHAR,
    to_object VARCHAR,
    to_column VARCHAR,
    rule_type VARCHAR,
    rule_text VARCHAR
);

CREATE TABLE MFG_DG_DEMO.GOV.RECONCILIATION (
    sort_order NUMBER(38, 0),
    check_name VARCHAR,
    raw_picture VARCHAR,
    certified_result VARCHAR,
    residual VARCHAR
);

INSERT INTO MFG_DG_DEMO.GOV.LAYER_CATALOG (
    sort_order, layer_name, manufacturing_content, governance_question
)
VALUES
    (1, 'Source / ERP and supplier file', 'Item master, sales orders, inventory snapshot, purchase-order receipts, supplier part numbers', 'What did the plant and the supplier actually send?'),
    (2, 'Staging', 'Same rows, typed and trimmed, still on source keys', 'Is the extract complete and is each column the type the map says it is?'),
    (3, 'MDM', 'Golden product GP-10042, crosswalk, unit conversion, match exceptions', 'Which source numbers are approved as the same product?'),
    (4, 'EDW', 'Product dimension; order, inventory, and receipt facts in eaches', 'What is the enterprise grain for demand, stock, and inbound supply?'),
    (5, 'Reporting', 'One row for GP-10042: demand 22 EA, available 16 EA, short 6 EA', 'What number is the business allowed to publish?'),
    (6, 'Governance', 'Mapping catalog, profile results, lineage edges, reconciliation results, exception queue', 'Can I defend the published number?');

INSERT INTO MFG_DG_DEMO.GOV.DATA_MAPPING (
    source_object, source_field, business_term, mdm_attribute, edw_column, report_field
)
VALUES
    ('RAW.ERP_ITEM_MASTER', 'ITEM_NO', 'Plant item number', 'MDM.PRODUCT_XREF.SOURCE_ITEM_NO', 'EDW.FACT_ORDER_LINE.SOURCE_ITEM_NO', 'RPT.EXCEPTION_QUEUE.SOURCE_ITEM_NO'),
    ('RAW.ERP_SALES_ORDER_LINE', 'ORDER_QTY', 'Ordered quantity', 'MDM.UOM_CONVERSION.CONVERSION_FACTOR', 'EDW.FACT_ORDER_LINE.QTY_EA', 'RPT.PRODUCT_POSITION.DEMAND_EA'),
    ('RAW.ERP_SALES_ORDER_LINE', 'ORDER_UOM', 'Unit of measure', 'MDM.UOM_CONVERSION.FROM_UOM', 'EDW.FACT_ORDER_LINE.SOURCE_UOM', 'RPT.PRODUCT_POSITION.DEMAND_EA'),
    ('RAW.ERP_INVENTORY_SNAPSHOT', 'ON_HAND_QTY', 'On-hand quantity', 'MDM.UOM_CONVERSION.CONVERSION_FACTOR', 'EDW.FACT_INVENTORY_SNAPSHOT.QTY_EA', 'RPT.PRODUCT_POSITION.AVAILABLE_EA'),
    ('RAW.ERP_INVENTORY_SNAPSHOT', 'QTY_UOM', 'Unit of measure', 'MDM.UOM_CONVERSION.FROM_UOM', 'EDW.FACT_INVENTORY_SNAPSHOT.SOURCE_UOM', 'RPT.PRODUCT_POSITION.AVAILABLE_EA'),
    ('RAW.ERP_INVENTORY_SNAPSHOT', 'STOCK_STATUS', 'Stock status', 'Measure rule: AVAILABLE only', 'EDW.FACT_INVENTORY_SNAPSHOT.STOCK_STATUS', 'RPT.PRODUCT_POSITION.AVAILABLE_EA'),
    ('RAW.SUPPLIER_PART', 'VENDOR_PART_NO', 'Supplier part number', 'MDM.PRODUCT_XREF.SOURCE_ITEM_NO', 'EDW.FACT_RECEIPT.VENDOR_PART_NO', 'RPT.PRODUCT_POSITION.GOLDEN_ITEM_ID'),
    ('RAW.MDM_PRODUCT_XREF_EXPORT', 'GOLDEN_ITEM_ID', 'Global product id', 'MDM.GOLDEN_PRODUCT.GOLDEN_ITEM_ID', 'EDW.DIM_PRODUCT.GOLDEN_ITEM_ID', 'RPT.PRODUCT_POSITION.GOLDEN_ITEM_ID'),
    ('RAW.PO_RECEIPT', 'RECEIPT_QTY', 'Received quantity', 'MDM.UOM_CONVERSION.CONVERSION_FACTOR', 'EDW.FACT_RECEIPT.RECEIPT_QTY_EA', 'RPT.PRODUCT_POSITION.RECEIVED_EA'),
    ('RAW.PO_RECEIPT', 'PUTAWAY_QTY', 'Putaway quantity', 'MDM.UOM_CONVERSION.CONVERSION_FACTOR', 'EDW.FACT_RECEIPT.PUTAWAY_QTY_EA', 'RPT.PRODUCT_POSITION.PUTAWAY_EA');
