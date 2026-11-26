# Tie-out

Figures the warehouse has to reproduce for golden product `GP-10042` (gear pump, 1 in, rev C). `GOV.RECONCILIATION` calculates these rows from the facts. Deploy fails if they drift. The queries that return this table, and what each column means, are in [validation.md](validation.md).

| Check | Raw picture | Certified result | Residual |
| --- | --- | --- | --- |
| Product keys | 3 ERP items + 1 supplier part | 1 golden product, GP-10042 | Legacy item 88102 has no approved crosswalk |
| Open demand | 10 EA + 3 CS + 5 EA | 22 EA | 3 CS converts to 12 EA; the 5 EA on 88102 stays in the exception queue |
| On-hand | 8 EA + 2 CS + 20 EA | 16 EA available | 2 CS converts to 8 EA; 20 EA is on QA hold and on the unmapped item |
| Position | Those raw piles cannot be subtracted | Short 6 EA (22 − 16) | The short uses only matched, converted, available quantity |
| Inbound supply | 20 EA received from ACME-77 | 16 EA put on the shelf | 4 EA received, not yet put away. That is timing, not a bad product map |
| Report vs warehouse | — | Report total = EDW total | Power BI, later, has to match this row |

## Words on this page

- **EA (each).** One pump. Certified quantities are in eaches.
- **CS (case).** A pack of pumps. The approved conversion is 1 CS = 4 EA. Three cases of demand are 12 eaches, and two cases on hand are 8 eaches.
- **QA hold.** Quantity in the building that quality has not released. It stays on the inventory fact and is left out of available quantity.
- **Putaway.** Moving a receipt onto the shelf so it becomes on-hand. A receipt can be recorded before putaway. That gap is timing.
- **Short.** Certified open demand minus certified available quantity. For this pump, 22 − 16 = 6 EA.
