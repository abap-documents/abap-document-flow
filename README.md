# abap-document-flow

Business document relationships, line allocations, partial deliveries, collective invoicing and settlement in ABAP.

Check remaining quantity for each source and line before posting. The caller owns locking, persistence and authorization.

Install the tagged source with abapGit in its own package. Use the paired -702 tag on older systems. Run `npm ci` and `npm test` on Node 22. Checks use synthetic data and transpiled ABAP. Target system activation remains unverified.

## Local event model

Run `node test.mjs` for two deliveries, a partial invoice, a collective final invoice, a return, credit and receipt. replay(events) reconstructs balances in insertion order. Use one stream per order and currency. Line keys are local to each document. A child selects a parent document and position. Quantities are thousandths, values are gross minor units. Rounding differences are allocated cumulatively. Returns are tracked separately and require explicit invoice credits. A cancellation reduces the open receivable without reopening a delivery. Records are operational simulations, not tax postings. Commit only after validating the full stream under a lock.
