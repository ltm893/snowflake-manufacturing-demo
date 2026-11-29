# STG schema

`STG` is the staging [layer](layers.md). It holds the same eight lists as [RAW](schema-raw.md). The words are trimmed, order quantities and shelf counts are numbers, and the inventory date is a real date. The item numbers are still the ones the plants and ACME sent. Abbreviations are in the [glossary](glossary.md).

The diagram matches RAW. The lines are matching columns, not enforced foreign keys. Item `88102` is still here, and it still has no crosswalk row. That gap is measured in [GOV](schema-gov.md) and explained in the [tie-out](tie-out.md).

## Tables

| Table | What it holds |
| --- | --- |
| `ERP_ITEM_MASTER` | The pump number each factory uses |
| `ERP_SALES_ORDER_LINE` | Open customer orders |
| `ERP_INVENTORY_SNAPSHOT` | What is in the building, and whether it is available or on quality hold |
| `SUPPLIER_PART` | ACME’s part number for the pump |
| `PO_RECEIPT` | Pumps received from ACME, and whether they were put on the shelf |
| `MDM_GOLDEN_PRODUCT_EXPORT` | The approved pump, `GP-10042` |
| `MDM_PRODUCT_XREF_EXPORT` | Which source numbers are that approved pump |
| `MDM_UOM_CONVERSION_EXPORT` | The rule that 1 case = 4 pumps |

## Diagram

```mermaid
erDiagram
  ERP_ITEM_MASTER ||--o{ ERP_SALES_ORDER_LINE : "plant_code, item_no"
  ERP_ITEM_MASTER ||--o{ ERP_INVENTORY_SNAPSHOT : "plant_code, item_no"
  ERP_ITEM_MASTER |o--o{ PO_RECEIPT : "putaway plant and item"
  SUPPLIER_PART ||--o{ PO_RECEIPT : "supplier_code, vendor_part_no"
  MDM_GOLDEN_PRODUCT_EXPORT ||--o{ MDM_PRODUCT_XREF_EXPORT : "golden_item_id"
  MDM_PRODUCT_XREF_EXPORT }o--o| ERP_ITEM_MASTER : "ERP item_no"
  MDM_PRODUCT_XREF_EXPORT }o--o| SUPPLIER_PART : "vendor_part_no"

  ERP_ITEM_MASTER {
    string plant_code
    string item_no
    string base_uom
  }
  ERP_SALES_ORDER_LINE {
    string order_no
    number line_no
    string plant_code
    string item_no
    number order_qty
  }
  ERP_INVENTORY_SNAPSHOT {
    date snapshot_date
    string plant_code
    string item_no
    number on_hand_qty
    string stock_status
  }
  SUPPLIER_PART {
    string supplier_code
    string vendor_part_no
  }
  PO_RECEIPT {
    string po_no
    string vendor_part_no
    number receipt_qty
    string putaway_status
  }
  MDM_GOLDEN_PRODUCT_EXPORT {
    string golden_item_id
    string revision
  }
  MDM_PRODUCT_XREF_EXPORT {
    string source_system
    string source_item_no
    string golden_item_id
  }
  MDM_UOM_CONVERSION_EXPORT {
    string from_uom
    string to_uom
    number conversion_factor
  }
```

## See also

- [RAW](schema-raw.md), the same lists before typing
- [MDM](schema-mdm.md), built from the three master-data tables in this schema
- [Layers](layers.md)
