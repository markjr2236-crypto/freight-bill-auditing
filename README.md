# Freight Bill Auditing

Freight bill audit contract for verifying transportation invoices and recovering overcharges. Shippers submit invoices for audit, auditors validate rates and identify errors, and the system tracks refund claims from discovery through processing.

The workflow starts with invoice submission, followed by rate validation where auditors compare expected vs actual rates. When discrepancies are found, audit findings are recorded with error types and amounts. Findings must be verified before shippers can file refund claims. This two-step verification (finding + verification) adds integrity to the audit process.

Refund processing tracks both requested and approved amounts, allowing for partial refunds when warranted. The contract prevents double-processing of claims and ensures only invoice shippers can claim their own refunds. Status tracking throughout the audit lifecycle provides transparency for all parties involved in freight cost recovery.
