# Glossary

Abbreviations used in these notes. The meaning is the one this demo uses.

| Acronym | Meaning | In this demo |
| --- | --- | --- |
| BI | Business intelligence | Power BI is the report tool. It may read only the `RPT` views, and it must not re-derive the certified measures. |
| CLI | Command-line interface | The `snow` command. `scripts/deploy.sh` uses it to run the SQL. |
| CS | Case | A pack of pumps. The approved conversion is 1 CS = 4 EA. |
| DAX | Data Analysis Expressions | The formula language in Power BI. Demand, available, short, received, and putaway stay in the warehouse view. |
| DQ | Data quality | `GOV.DQ_EXCEPTION` holds source rows that cannot be published, such as legacy item `88102`. |
| EA | Each | One pump. Certified quantities are in eaches. |
| EDW | Enterprise data warehouse | The `EDW` schema. Order, inventory, and receipt facts live here in eaches, with the golden item id attached when the crosswalk matches. |
| ERP | Enterprise resource planning | The plant system. It sends the item master, sales orders, the inventory snapshot, and purchase-order receipts. |
| GOV | Governance | The `GOV` schema. It holds the layer catalog, the field map, profile results, lineage, reconciliation, and the exception rows. |
| MDM | Master data management | The `MDM` schema, and the practice of keeping one approved product record. It holds golden product `GP-10042`, the crosswalk, and the case-to-each conversion. |
| QA | Quality assurance | QA hold is quantity in the building that quality has not released. It stays on the inventory fact and is left out of available quantity. |
| RPT | Reporting | The `RPT` schema. `RPT.PRODUCT_POSITION` is the certified row for `GP-10042`. `RPT.EXCEPTION_QUEUE` is what was withheld. |
