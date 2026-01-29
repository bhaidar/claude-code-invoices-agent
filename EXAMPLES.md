# Customization Examples

Real-world examples of adapting this plugin for different invoice formats.

## Example 1: Add Tax Breakdown

**Scenario**: Your invoices show tax breakdown as `Tax (8.5%): $45.67`

**Prompt to Claude Code**:
```
Add tax extraction to the invoice processor:
- tax_rate: percentage value (e.g., 8.5)
- tax_amount: dollar amount (e.g., 45.67)
- total_before_tax: calculated from total - tax

The tax appears in PDF as "Tax (X.X%): $XX.XX"
Add these columns to invoices.csv after total_amount_payable.
```

**Expected Changes**:
- `.claude/agents/invoice-processor.md`: New regex patterns for tax
- CSV header updated with 3 new columns
- Calculation logic for total_before_tax

---

## Example 2: Extract Purchase Order Numbers

**Scenario**: Invoices include `PO #: ABC-12345` that you need to track

**Prompt to Claude Code**:
```
Extract Purchase Order number from invoices.
It appears as "PO #: " followed by format ABC-12345 or similar.
Add po_number column to invoices.csv after invoice_id.
Handle cases where PO number is missing (use empty string).
```

**Test Case**:
```csv
invoice_id,po_number,order_date,...
INV-001,ABC-12345,2024-01-15,...
INV-002,,2024-01-16,...  ← Missing PO handled gracefully
```

---

## Example 3: Multi-Currency Support

**Scenario**: Invoices in USD, EUR, GBP with amounts like `€1,234.56`

**Prompt to Claude Code**:
```
Add multi-currency support:
1. Extract currency symbol/code (USD, EUR, GBP, $, €, £)
2. Add 'currency' column to invoices.csv
3. Keep amounts as-is (don't convert)
4. Update all amount fields (subtotal, total, etc.) to preserve currency format

Currency appears before amounts like "€1,234.56" or after like "1234.56 EUR"
```

**Output**:
```csv
invoice_id,currency,total_amount_payable,...
INV-001,USD,1234.56,...
INV-002,EUR,987.65,...
INV-003,GBP,2345.00,...
```

---

## Example 4: Payment Terms & Due Dates

**Scenario**: Extract payment terms like `Net 30` and calculate due dates

**Prompt to Claude Code**:
```
Extract payment terms and due dates:
- payment_terms: text like "Net 30", "Due on Receipt", "Net 15"
- due_date: calculate from order_date + payment terms

Payment terms appear as standalone text near bottom of invoice.
For "Net XX", add XX days to order_date.
For "Due on Receipt", due_date = order_date.
Add these columns after total_amount_payable.
```

---

## Example 5: Line Items with SKUs

**Scenario**: Line items have SKU codes like `DK-100` before product names

**Prompt to Claude Code**:
```
Update line item extraction to capture SKUs.
Format: "DK-100 | Office Desk | 2 | $500.00"

Add 'sku' column as first column in line_items.csv.
SKU format is 2-3 letters, dash, 2-4 digits.
Handle missing SKUs (some items don't have them).
```

**Output**:
```csv
invoice_id,line_number,sku,product_name,...
INV-001,1,DK-100,Office Desk,...
INV-001,2,,Miscellaneous Item,...  ← No SKU
```

---

## Example 6: Shipping Address vs Billing Address

**Scenario**: Separate shipping and billing addresses on invoice

**Prompt to Claude Code**:
```
Currently we extract one address. Update to extract both:

Billing Address (labeled "Bill To:"):
- billing_name
- billing_street
- billing_city
- billing_state
- billing_postal_code

Shipping Address (labeled "Ship To:"):
- shipping_name
- shipping_street
- shipping_city
- shipping_state
- shipping_postal_code

Replace current address fields with these new ones in invoices.csv.
```

---

## Example 7: Discount Handling

**Scenario**: Line items show both discount percentage and amount

**Prompt to Claude Code**:
```
Line items show: "Office Chair | 2 | $150.00 | 10% | $270.00"
This means: 2 × $150 = $300, minus 10% ($30) = $270

Update line_items.csv to include:
- unit_price (before discount)
- discount_percent
- discount_amount (calculated)
- line_total (after discount)

Some items have no discount (show 0% and $0.00).
```

---

## Example 8: Multi-Page Invoice Support

**Scenario**: Large orders span 2-3 pages with items on each page

**Prompt to Claude Code**:
```
My invoices are multi-page PDFs. Line items continue across pages.
Currently only extracting items from first page.

Update to:
1. Read all pages from PDF
2. Continue line item extraction across page boundaries
3. Ignore page headers/footers that repeat on each page
4. Stop at "Subtotal:" which marks end of line items

Header format: "Page X of Y" at top
Footer format: Company info at bottom
```

---

## Example 9: Handling Special Characters

**Scenario**: Product names with special characters like `Café Table` or `15" Monitor`

**Prompt to Claude Code**:
```
Product names contain special characters that break CSV:
- Accented characters: é, ñ, ü
- Quotes: 15" Monitor
- Commas: "Desk, Executive"

Update CSV writing to:
1. Preserve UTF-8 characters properly
2. Quote fields containing commas
3. Escape double quotes (15" → 15"" or 15\")

Test with sample: Café "Executive" Desk, 60"
```

---

## Example 10: Non-English Invoices (Spanish)

**Scenario**: Spanish invoices with different field labels

**Prompt to Claude Code**:
```
My invoices are in Spanish. Update extraction patterns:

English → Spanish:
- "Invoice ID" → "Factura Nº"
- "Customer" → "Cliente"
- "Date" → "Fecha"
- "Total" → "Total a Pagar"
- "Quantity" → "Cantidad"
- "Unit Price" → "Precio Unitario"

Keep CSV headers in English for standardization.
Handle both date formats: DD/MM/YYYY (Spanish) and MM/DD/YYYY.
```

---

## Example 11: Batch Processing by Date Range

**Scenario**: Process only invoices from specific month

**Prompt to Claude Code**:
```
Modify process-invoices command to accept date range:

Usage: /process-invoices 2024-01

This should:
1. Only process PDFs with "2024-01" in filename
2. Or parse date from PDF and filter
3. Create output in output/2024-01/ subdirectory

Show count of matched invoices before processing.
```

---

## Example 12: Error Validation Rules

**Scenario**: Flag suspicious invoices for review

**Prompt to Claude Code**:
```
Add validation to flag issues in extracted data:

1. Total amount mismatch (sum of line items ≠ invoice total)
2. Missing required fields (customer_name, total)
3. Duplicate invoice_id detected
4. Unusually large amounts (> $10,000)

Add 'validation_warnings' column to invoices.csv.
Format: "TOTAL_MISMATCH|LARGE_AMOUNT" (pipe-separated flags)
Empty if no issues.
```

**Output**:
```csv
invoice_id,total,validation_warnings,...
INV-001,500.00,,...  ← OK
INV-002,25000.00,LARGE_AMOUNT,...  ← Flagged
INV-003,150.00,TOTAL_MISMATCH,...  ← Sum ≠ total
```

---

## Example 13: Export to Excel Instead of CSV

**Scenario**: Business users prefer .xlsx with formatted numbers

**Prompt to Claude Code**:
```
Change output from CSV to Excel format:

1. Create output/invoices.xlsx with 2 sheets:
   - Sheet 1: "Invoices" (header data)
   - Sheet 2: "Line Items" (line items)

2. Format columns:
   - Currency columns: $#,##0.00
   - Date columns: MM/DD/YYYY
   - Percentage columns: 0.0%

3. Freeze first row (headers)
4. Auto-size columns

Use a Python library like openpyxl or similar.
```

---

## Example 14: Database Direct Insert

**Scenario**: Skip CSV, insert directly to PostgreSQL

**Prompt to Claude Code**:
```
Instead of CSV output, insert directly to PostgreSQL:

Connection: postgresql://user:pass@localhost/invoices_db

Tables:
- invoices (same columns as CSV)
- line_items (same columns as CSV)

Update agent to:
1. Connect to database
2. INSERT extracted data directly
3. Handle duplicate invoice_ids (UPDATE or skip)
4. Log successful inserts to logs/database.log

Add database credentials to .env file (don't hardcode).
```

---

## Example 15: Incremental Processing

**Scenario**: Process only new PDFs since last run

**Prompt to Claude Code**:
```
Track processed invoices to avoid reprocessing:

1. Create tracking file: output/.processed_files.txt
2. Before processing, check if PDF already in tracking file
3. Only process new PDFs
4. Append to CSVs (don't overwrite)
5. Update tracking file after successful processing

Usage: /process-invoices --incremental

Show count of new vs already processed files.
```

---

## How to Use These Examples

1. **Copy the prompt** from the example that matches your needs
2. **Paste into Claude Code** conversation
3. **Review the changes** Claude Code proposes
4. **Test with 1-2 sample PDFs** before running on all invoices
5. **Iterate** if extraction isn't perfect

## Combining Multiple Examples

You can combine multiple customizations:

```
I need to:
1. Add tax breakdown (Example 1)
2. Extract PO numbers (Example 2)
3. Support multi-currency (Example 3)
4. Add validation rules (Example 12)

Update the invoice processor to handle all of these.
Use the patterns from the examples above.
```

Claude Code will integrate all changes into a cohesive solution.

## Need Help?

If your invoice format is significantly different, provide Claude Code with:
1. **Sample PDF text** (first 20-30 lines)
2. **What fields you need** (list them)
3. **Expected CSV output** (show 2-3 example rows)

Example prompt:
```
Here's what my invoice PDF text looks like:
[paste text]

I need to extract these fields:
- invoice_number
- customer_name
- total_amount

Expected CSV output:
invoice_number,customer_name,total_amount
ABC-001,ACME Corp,1234.56
ABC-002,Widgets Inc,987.00

Create the extraction agent for this format.
```
