# Layers

Northline Components, one gear pump (`GP-10042`). Each layer answers a different governance question. The same six rows are loaded into `GOV.LAYER_CATALOG`.

| Layer | Manufacturing content | Governance question |
| --- | --- | --- |
| [Source / ERP and supplier file](schema-raw.md) | Item master, sales orders, inventory snapshot, purchase-order receipts, supplier part numbers | What did the plant and the supplier actually send? |
| [Staging](schema-stg.md) | Same rows, typed and trimmed, still on source keys | Is the extract complete and is each column the type the map says it is? |
| [MDM](schema-mdm.md) | Golden product `GP-10042`, crosswalk, unit conversion, match exceptions | Which source numbers are approved as the same product? |
| [EDW](schema-edw.md) | Product dimension; order, inventory, and receipt facts in eaches | What is the enterprise grain for demand, stock, and inbound supply? |
| [Reporting](schema-rpt.md) | One row for `GP-10042`: demand 22 EA, available 16 EA, short 6 EA | What number is the business allowed to publish? |
| [Governance](schema-gov.md) | Mapping catalog, profile results, lineage edges, reconciliation results, exception queue | Can I defend the published number? |

## Words on this page

- **Plant.** A factory site that keeps its own item number. In this demo the sites are Austin, Cleveland, and a legacy site.
- **Golden record.** The one approved product id the report is allowed to use. Here that id is `GP-10042`.
- **Crosswalk.** The approved list that says which plant item numbers and which supplier part numbers are that golden product.
- **EDW.** The enterprise warehouse. Order, inventory, and receipt facts live here in eaches, at source grain, with the golden id attached when the crosswalk matches.
