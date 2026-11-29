# EDW schema

`EDW` is the enterprise-warehouse [layer](layers.md). Orders, shelf counts, and ACME receipts are stored in single pumps. A row is tagged with `GP-10042` only when [MDM](schema-mdm.md) has an approved match. Item `88102` stays in the facts with a blank golden item id, and quality hold stays on the inventory fact. Abbreviations are in the [glossary](glossary.md).

The published totals in [RPT](schema-rpt.md) are calculated from these tables. The before-and-after comparison is in the [tie-out](tie-out.md).

## Tables

| Table | What it holds |
| --- | --- |
| `DIM_PLANT` | Austin, Cleveland, and the legacy site |
| `DIM_PRODUCT` | `GP-10042` |
| `FACT_ORDER_LINE` | Customer orders, in single pumps |
| `FACT_INVENTORY_SNAPSHOT` | Shelf counts, in single pumps, including quality hold |
| `FACT_RECEIPT` | ACME receipts, in single pumps |

## Diagram

```mermaid
erDiagram
  DIM_PLANT ||--o{ FACT_ORDER_LINE : "plant_code"
  DIM_PLANT ||--o{ FACT_INVENTORY_SNAPSHOT : "plant_code"
  DIM_PLANT |o--o{ FACT_RECEIPT : "putaway_plant_code"
  DIM_PRODUCT |o--o{ FACT_ORDER_LINE : "golden_item_id"
  DIM_PRODUCT |o--o{ FACT_INVENTORY_SNAPSHOT : "golden_item_id"
  DIM_PRODUCT |o--o{ FACT_RECEIPT : "golden_item_id"

  DIM_PLANT {
    string plant_code
    string plant_name
  }
  DIM_PRODUCT {
    string golden_item_id
    string product_name
    string revision
  }
  FACT_ORDER_LINE {
    string order_no
    string source_item_no
    string golden_item_id
    number qty_ea
  }
  FACT_INVENTORY_SNAPSHOT {
    date snapshot_date
    string source_item_no
    string golden_item_id
    number qty_ea
    string stock_status
  }
  FACT_RECEIPT {
    string po_no
    string vendor_part_no
    string golden_item_id
    number receipt_qty_ea
    number putaway_qty_ea
    string putaway_status
  }
```

A blank `golden_item_id` means the source number did not match. The optional lines into `DIM_PRODUCT` are those blanks. `FACT_RECEIPT` also keeps `putaway_golden_item_id` so a putaway onto Cleveland item `44018-CS` can be checked against the same pump.

## See also

- [STG](schema-stg.md), the source of these rows
- [RPT](schema-rpt.md), the certified totals
- [Validation queries](validation.md)
