# Quick Start Guide

Get started processing invoices in under 5 minutes.

## Prerequisites

1. **Claude Code CLI** installed and authenticated
2. **PDF invoices** in a directory
3. **5 minutes** of your time

## Step 1: Clone or Copy This Plugin

```bash
# Option A: Clone entire repo
git clone [your-repo-url] invoice-processor
cd invoice-processor

# Option B: Copy just the .claude folder to your project
cp -r .claude /path/to/your/project/
```

## Step 2: Add Your Invoices

Put your PDF invoices in the `invoices/` directory:

```bash
mkdir -p invoices
cp /path/to/your/pdfs/*.pdf invoices/
```

Or update `.claude/commands/process-invoices.md` to point to your existing directory.

## Step 3: Run the Processor

In Claude Code:

```bash
/process-invoices
```

That's it! The plugin will:
1. Find all PDFs
2. Spawn background agents (1 per PDF)
3. Extract data to CSV
4. Merge results
5. Show summary

## Step 4: Check Results

```bash
# View invoice headers
cat output/invoices.csv

# View line items
cat output/line_items.csv

# Count invoices processed
wc -l output/invoices.csv
```

## Step 5: Analyze Your Data

### Quick Stats

```bash
# Total revenue
awk -F, 'NR>1 {sum+=$14} END {printf "$%.2f\n", sum}' output/invoices.csv

# Number of unique customers
cut -d, -f5 output/invoices.csv | tail -n +2 | sort -u | wc -l

# Top 5 customers
cut -d, -f5 output/invoices.csv | tail -n +2 | sort | uniq -c | sort -rn | head -5
```

### Import to Spreadsheet

Open `output/invoices.csv` and `output/line_items.csv` in:
- Excel
- Google Sheets
- Numbers
- LibreOffice Calc

### Import to Database

```bash
# SQLite
sqlite3 invoices.db
.mode csv
.import output/invoices.csv invoices
.import output/line_items.csv line_items

# Now query with SQL
SELECT customer_name, COUNT(*), SUM(total_amount_payable)
FROM invoices
GROUP BY customer_name
ORDER BY SUM(total_amount_payable) DESC
LIMIT 10;
```

## Common Issues

### "No PDFs found"

```bash
# Check invoice directory
ls -la invoices/*.pdf

# Update directory in .claude/commands/process-invoices.md
```

### "Extraction errors"

```bash
# Check error log
cat logs/errors.log

# Test with single PDF first
# Tell Claude Code: "Process only invoices/sample.pdf"
```

### "Wrong data extracted"

Your invoice format is different. See [EXAMPLES.md](EXAMPLES.md) for customization.

**Quick fix**: Tell Claude Code:
```
"The customer name is not extracting correctly.
Here's what the PDF text looks like:
[paste 5-10 lines from your PDF]

Fix the extraction pattern."
```

## Customization in 30 Seconds

### Change What Fields Are Extracted

```
Claude Code, I need to also extract:
- Payment terms (appears as "Net 30")
- PO number (appears as "PO #: ABC123")

Add these to invoices.csv
```

### Change Output Format

```
Export to JSON instead of CSV
```

### Process Only Recent Invoices

```
Only process PDFs from January 2024
(filename contains "2024-01")
```

## Next Steps

- **Read [README.md](README.md)** for full documentation
- **Check [EXAMPLES.md](EXAMPLES.md)** for customization examples
- **See [CONTRIBUTING.md](CONTRIBUTING.md)** to contribute back

## Getting Help

1. Check `logs/errors.log` for error details
2. Try processing 1 invoice first to debug
3. Show Claude Code your PDF text and ask for help
4. Open GitHub issue with details

## Success Checklist

- [ ] Plugin discovered by Claude Code
- [ ] PDFs found in invoices directory
- [ ] Command runs without errors
- [ ] CSV files created in output/
- [ ] Data looks correct in first 5 rows
- [ ] No errors in logs/errors.log
- [ ] Ready to analyze!

---

**Time to first results**: ~5-10 minutes for 1,000 invoices ⚡
