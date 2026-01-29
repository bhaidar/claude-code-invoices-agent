# Invoice Processing Plugin for Claude Code

> **Massively parallel invoice processing**: Extract structured data from 1,000+ PDF invoices to normalized CSV files using Claude Code's agent system.

Process an entire directory of invoice PDFs in minutes by spawning one background agent per PDF. Each agent independently extracts invoice headers and line items into CSV format, then all results are merged into consolidated, analysis-ready files.

## Why This Plugin?

**Perfect for:**
- Accounting firms processing client invoices in bulk
- E-commerce companies consolidating vendor invoices
- Data analysis of historical invoice records
- Migrating from paper/PDF to structured data
- Building invoice datasets for ML/reporting

**Not suitable for:**
- Real-time invoice processing (use API integrations instead)
- Invoices requiring human review/approval workflows
- Complex multi-format invoices needing visual analysis
- Regulatory compliance requiring audit trails

## Features

- **Massive Parallelization**: Spawns 1 background agent per PDF (1,007+ agents simultaneously)
- **Fast Processing**: Processes all invoices in ~5-10 minutes
- **Normalized Output**: Generates relational CSV structure (invoices + line items)
- **Progress Tracking**: Real-time monitoring via JSON status file
- **Error Handling**: Graceful failures with detailed error logs
- **Project-Level Plugin**: Shareable via Git, no global installation

## Quick Start

> **New to this plugin?** See [QUICKSTART.md](QUICKSTART.md) for a 5-minute getting started guide.

> **Need to customize?** Check [EXAMPLES.md](EXAMPLES.md) for 15+ real-world customization examples.

### 1. Install Plugin

The plugin is already installed in this project. Claude Code auto-discovers it from the `.claude/` directory.

### 2. Process All Invoices

```bash
/process-invoices
```

This command will:
1. Scan `invoices/` directory for PDFs (1,007 files found)
2. Spawn 1,007 background agents in parallel
3. Each agent processes 1 PDF → extracts data → writes CSV
4. Merge all individual CSVs into consolidated files
5. Display summary statistics

### 3. Monitor Progress

While processing, check status:
```bash
# Watch progress in real-time
watch -n 5 cat output/processing_status.json

# Or check background tasks
/tasks
```

### 4. View Results

Output files:
- `output/invoices.csv` - Invoice headers (1,007 rows)
- `output/line_items.csv` - Line items (3,000+ rows)
- `output/individual/` - Individual CSVs (2,014 files)
- `logs/errors.log` - Processing errors (if any)

## Architecture

### Directory Structure
```
.
├── .claude/
│   ├── plugin.json                    # Plugin manifest
│   ├── commands/
│   │   └── process-invoices.md        # Main command
│   └── agents/
│       └── invoice-processor.md       # PDF extraction agent
├── invoices/                          # Input: 1,007 PDFs
├── output/
│   ├── invoices.csv                   # Output: Invoice headers
│   ├── line_items.csv                 # Output: Line items
│   ├── individual/                    # Per-invoice CSVs
│   └── processing_status.json         # Progress tracker
├── logs/
│   └── errors.log                     # Error log
└── scripts/
    └── merge-results.sh               # CSV consolidation
```

### Parallel Processing Flow

```
/process-invoices command
    ↓
Scan invoices/ → Find 1,007 PDFs
    ↓
Spawn 1,007 background agents (1 per PDF)
    ↓
┌─────────────────────────────────────────┐
│ Agent 1  Agent 2  ...  Agent 1,007      │ (parallel)
│   ↓        ↓             ↓               │
│ PDF→CSV  PDF→CSV      PDF→CSV           │
└─────────────────────────────────────────┘
    ↓
Wait for all agents to complete
    ↓
Run merge script → Consolidate CSVs
    ↓
Display summary & statistics
```

## CSV Schema

### invoices.csv
```csv
invoice_id,row_id,order_date,ship_mode,customer_name,postal_code,city,state,country,
subtotal,discount_percent,discount_amount,shipping_fee,total_amount_payable,order_id,
source_file,processed_at,status
```

### line_items.csv
```csv
invoice_id,line_number,product_name,category,sub_category,product_id,quantity,
unit_cost,amount
```

**Relationship**: `line_items.invoice_id` → `invoices.invoice_id` (1:many)

## Data Analysis Examples

### Top 10 Customers by Order Count
```bash
cut -d, -f5 output/invoices.csv | tail -n +2 | sort | uniq -c | sort -rn | head -10
```

### Total Revenue
```bash
awk -F, 'NR>1 {sum+=$14} END {printf "Total Revenue: $%.2f\n", sum}' output/invoices.csv
```

### Products by Category
```bash
cut -d, -f4 output/line_items.csv | tail -n +2 | sort | uniq -c | sort -rn
```

### Average Order Value
```bash
awk -F, 'NR>1 {sum+=$14; count++} END {printf "Average Order: $%.2f\n", sum/count}' output/invoices.csv
```

### Import to SQLite
```bash
sqlite3 invoices.db <<EOF
.mode csv
.import output/invoices.csv invoices
.import output/line_items.csv line_items

-- Query: Orders with most line items
SELECT i.customer_name, i.invoice_id, COUNT(*) as items
FROM invoices i
JOIN line_items li ON i.invoice_id = li.invoice_id
GROUP BY i.invoice_id
ORDER BY items DESC
LIMIT 10;
EOF
```

## Performance

- **Total Invoices**: 1,007 PDFs
- **Processing Time**: ~5-10 minutes (with full parallelization)
- **Per-Invoice Time**: ~5-10 seconds
- **Output Size**: ~1 MB (invoices.csv + line_items.csv)
- **Individual CSVs**: 2,014 files (1,007 invoices + 1,007 line items)

## Customizing for Your Invoice Format

This plugin was built for a specific invoice format. If your invoices have a different structure or you need different fields, here's how to adapt it:

### Step 1: Analyze Your Invoice Format

First, understand what data you need to extract. Common scenarios:

**Different Field Requirements**
- Your invoices might have: tax breakdown, payment terms, PO numbers, due dates, sales rep info
- Your line items might include: SKUs, manufacturer codes, weights, dimensions, tax rates

**Different Layout**
- Multi-page invoices
- Table-based vs. text-based line items
- Non-English invoices
- Invoices with logos/graphics that affect text extraction

### Step 2: Prompt Claude Code to Customize

Simply tell Claude Code what you need. Here are example prompts:

#### Example 1: Add Tax Fields
```
I need to extract tax information from my invoices. Add these fields to the CSV output:
- tax_rate (percentage)
- tax_amount (dollar amount)
- total_before_tax

The tax appears in the PDF as "Tax (8.5%): $45.67"
```

#### Example 2: Different Line Item Format
```
My invoice line items have this format:
SKU | Description | Qty | Unit Price | Discount | Extended Price

Update the extraction to capture SKU and Discount columns, and adjust the regex patterns.
```

#### Example 3: Multi-Page Invoices
```
My invoices are multi-page PDFs where line items span across pages.
Modify the agent to handle page breaks and continue item extraction across pages.
```

#### Example 4: Non-English Invoices
```
My invoices are in Spanish. Update the extraction patterns to recognize:
- "Factura Nº" instead of "Invoice ID"
- "Cliente" instead of "Customer"
- "Total a Pagar" instead of "Total Amount Payable"
```

#### Example 5: Add Business-Specific Fields
```
I need to extract these additional fields that are unique to my business:
- PO Number (appears as "PO#: ABC-1234")
- Payment Terms (appears as "Net 30" or "Due on Receipt")
- Sales Representative (appears as "Rep: John Smith")

Add these to the invoices.csv output.
```

### Step 3: Test with Sample Invoices

After Claude Code makes the changes:

1. **Test with 1 invoice first**:
   ```bash
   # Modify process-invoices command to process just one PDF
   # Claude Code: "Update the command to process only invoices/sample.pdf for testing"
   ```

2. **Verify the CSV output**:
   ```bash
   cat output/individual/sample_invoice.csv
   cat output/individual/sample_line_items.csv
   ```

3. **Iterate if needed**:
   ```bash
   # Show Claude Code the actual output vs expected
   "The customer_name field is extracting 'Invoice' instead of the actual name.
   Here's what the PDF looks like: [paste relevant PDF text]
   Fix the regex pattern."
   ```

4. **Scale to all invoices** once satisfied with 1-2 samples

### Step 4: Common Customization Points

The main files you'll be customizing:

#### `.claude/agents/invoice-processor.md`
This is where the extraction magic happens. Key sections:

- **CSV Schema**: Update the column headers and structure
- **Regex Patterns**: Adjust to match your invoice format
- **Parsing Logic**: Modify how data is extracted and cleaned
- **Error Handling**: Add validation for your specific fields

**Example prompt to modify:**
```
Update invoice-processor.md to extract PO Number. It appears after
"Purchase Order:" in the PDF. Add it to the invoices.csv as po_number column.
```

#### `.claude/commands/process-invoices.md`
This orchestrates the batch processing:

- **PDF Directory**: Point to your invoice folder
- **Output Paths**: Change where CSVs are saved
- **Batch Size**: Adjust for system limits
- **Merge Logic**: Update if you changed the CSV schema

**Example prompt to modify:**
```
Change the input directory from invoices/ to data/2024-invoices/.
Also create monthly subdirectories in output/ based on invoice date.
```

#### `scripts/merge-results.sh`
This consolidates individual CSVs:

- **Column Headers**: Must match your CSV schema
- **Sort Order**: Change how rows are sorted
- **Filtering**: Add logic to exclude certain invoices

**Example prompt to modify:**
```
Update merge script to sort invoices by order_date instead of invoice_id.
Also exclude any invoices where status is 'CANCELLED'.
```

### Real-World Customization Example

Here's a complete example of adapting for a different format:

**Original format** (this plugin):
```
Invoice ID: 12345
Customer: John Doe
1. Office Chair | Qty: 2 | $150.00
Total: $300.00
```

**Your format**:
```
INVOICE #: ABC-2024-001
PO: PO-5678
Bill To: ACME Corporation
Item | SKU | Qty | Price | Disc% | Total
Desk | DK-100 | 1 | 500.00 | 10% | 450.00
Net 30 Days
Amount Due: $450.00
```

**Prompt to Claude Code**:
```
My invoices have a different format. I need to extract:

Invoice header fields:
- invoice_number (format: ABC-YYYY-NNN after "INVOICE #:")
- po_number (format: PO-NNNN after "PO:")
- customer_name (after "Bill To:")
- payment_terms (e.g., "Net 30 Days")
- amount_due (after "Amount Due:")

Line item fields:
- item_name
- sku
- quantity
- price
- discount_percent
- total

The line items are in a table format. First row is headers: "Item | SKU | Qty | Price | Disc% | Total"

Update the invoice-processor agent to extract these fields and create the appropriate CSV structure.
```

### Tips for Successful Customization

1. **Start simple**: Extract core fields first, add optional fields later
2. **Use real samples**: Test with actual PDFs, not hypothetical examples
3. **Iterate incrementally**: Make one change at a time and verify
4. **Check edge cases**: Test with shortest invoice, longest invoice, invoice with missing fields
5. **Version control**: Commit working state before making changes
6. **Document patterns**: Note any weird formats or special cases in comments

### Getting Help from Claude Code

If extraction isn't working:

```
"I'm getting incorrect data for customer_name. Here's what the PDF text looks like:
[paste 10-15 lines from PDF]

The customer name should be 'ABC Corp' but I'm getting 'Bill To:'.
Fix the extraction pattern."
```

If you need to understand what's happening:

```
"Explain how the invoice-processor agent extracts line items.
I need to modify it for a different table format."
```

If performance is slow:

```
"Processing 5,000 invoices takes too long. Can we optimize the agent
or process in smaller batches?"
```

### Directory Structure Customization

You can organize outputs differently:

```
"Instead of output/invoices.csv, create separate files by month:
- output/2024-01/invoices.csv
- output/2024-01/line_items.csv
- output/2024-02/invoices.csv
etc.

Parse the invoice date and route to the appropriate directory."
```

### Advanced: Supporting Multiple Invoice Formats

If you receive invoices from different vendors:

```
"I receive invoices from 3 different vendors, each with different formats.
Create a dispatcher that:
1. Identifies the vendor from the PDF (logo or text pattern)
2. Routes to vendor-specific extraction agent
3. Normalizes output to common CSV schema"
```

## Troubleshooting

### No PDFs Found
```bash
# Check if PDFs exist
ls -la invoices/*.pdf

# Verify directory path
pwd
```

### Processing Hangs
```bash
# Check background tasks
/tasks

# View progress
cat output/processing_status.json

# Check errors
tail -f logs/errors.log
```

### Merge Fails
```bash
# Run merge manually
bash scripts/merge-results.sh

# Check individual CSVs
ls -la output/individual/ | wc -l  # Should be 2,014 files
```

### Agent Errors
```bash
# View error log
cat logs/errors.log

# Check specific failed invoice
grep "invoice_name" logs/errors.log
```

## Requirements

- **Claude Code CLI**: Latest version
- **Skills**: `document-skills:pdf` (for PDF reading)
- **System**: Ability to spawn 1,000+ background agents
- **Disk Space**: ~100 MB for output files

## License

MIT

## FAQ

### How accurate is the extraction?

Accuracy depends on invoice format consistency. For structured PDFs with text (not scanned images):
- **90-95% accuracy** for standard fields (amounts, dates, IDs)
- **85-90% accuracy** for addresses and names
- **95%+ accuracy** for line item quantities/prices

Always spot-check results with a few samples before trusting large batches.

### Can it handle scanned/image PDFs?

Not out of the box. This plugin relies on text extraction. For scanned invoices, you'd need to:
1. Add OCR preprocessing (Tesseract, Adobe PDF API)
2. Update the agent to handle OCR output formatting

### How do I handle errors?

Check `logs/errors.log` for failures. Common issues:
- **Parsing errors**: Invoice format doesn't match regex patterns
- **Missing fields**: Not all invoices have same fields
- **Encoding issues**: Non-ASCII characters in PDFs

Re-process failed invoices individually to debug.

### Can I process invoices from multiple vendors?

Yes! Two approaches:
1. **Single agent**: Make patterns flexible enough to handle variations
2. **Multi-agent**: Create vendor-specific agents and route based on PDF characteristics

See "Advanced: Supporting Multiple Invoice Formats" in Customization section.

### What's the maximum number of invoices?

Tested up to 1,000+ invoices. Limits depend on:
- **System resources**: Each agent uses ~50-100MB RAM
- **Claude Code**: Background agent limits (if any)
- **Disk space**: ~1KB per invoice CSV

For 10,000+ invoices, consider batch processing in groups of 1,000.

### How much does this cost?

This uses Claude Code locally - costs are from:
- **Claude API usage**: ~$0.01-0.05 per invoice (varies by PDF complexity)
- **Compute**: Negligible (runs on your machine)

For 1,000 invoices: estimate $10-50 in API costs.

### Can I export to formats other than CSV?

Yes! Modify the agent to output:
- **JSON**: Easier for API integration
- **Excel**: Better for business users (requires library)
- **SQL**: Direct database insert statements
- **XML**: For ERP system imports

Prompt: "Change output from CSV to JSON format with nested line items"

### My invoices have multiple pages. Will this work?

Yes, the PDF skill reads all pages. However, you may need to adjust extraction logic for:
- Line items spanning multiple pages
- Summary totals on last page only
- Page headers/footers that interfere with parsing

### Can I run this on cloud/server?

Yes, as long as Claude Code CLI is installed:
- AWS EC2, Google Cloud, Azure VMs all work
- Docker container support (if Claude Code supports it)
- GitHub Actions for automated processing

### How do I update extraction patterns without coding?

Just tell Claude Code what to change:
```
"The invoice total is now labeled 'Amount Due' instead of 'Total'.
Update the extraction pattern."
```

No need to edit regex yourself - Claude Code will do it.

## Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md) for detailed guidelines.

Quick start:
1. Fork the repository
2. Create feature branch (`bill/feature-name`)
3. Test with sample invoices
4. Submit pull request

## Credits

Built with [Claude Code](https://claude.com/claude-code) plugin system. Demonstrates parallel background agent processing for large-scale document extraction.

## Support

- **Issues**: Report bugs at [GitHub Issues](https://github.com/anthropics/claude-code/issues)
- **Discussions**: Ask questions in repository Discussions
- **Claude Code Help**: Run `/help` or visit [docs](https://docs.anthropic.com/claude-code)

---

**Star this repo** if it helped you process your invoices! ⭐
