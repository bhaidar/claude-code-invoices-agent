#!/bin/bash
# merge-results.sh - Combine individual invoice CSVs into consolidated files

set -e  # Exit on any error

echo "Starting merge process..."

# Check if individual CSVs exist
if [ ! -d "output/individual" ] || [ -z "$(ls -A output/individual/*.csv 2>/dev/null)" ]; then
    echo "ERROR: No CSV files found in output/individual/"
    exit 1
fi

# Count files
INVOICE_FILES=$(find output/individual -name "invoice_*.csv" ! -name "*_items.csv" | wc -l | tr -d ' ')
ITEMS_FILES=$(find output/individual -name "invoice_*_items.csv" | wc -l | tr -d ' ')

echo "Found $INVOICE_FILES invoice files and $ITEMS_FILES item files"

# ============================================
# Merge Invoice Headers
# ============================================
echo "Merging invoice headers..."

# Get header from first file
FIRST_INVOICE=$(find output/individual -name "invoice_*.csv" ! -name "*_items.csv" | sort | head -1)

if [ -z "$FIRST_INVOICE" ]; then
    echo "ERROR: No invoice CSV files found"
    exit 1
fi

# Write header to output file
head -1 "$FIRST_INVOICE" > output/invoices.csv

# Append all data rows (skip headers)
find output/individual -name "invoice_*.csv" ! -name "*_items.csv" | sort | while read file; do
    tail -n +2 "$file" >> output/invoices.csv
done

# Count result rows
INVOICE_ROWS=$(wc -l < output/invoices.csv | tr -d ' ')
INVOICE_DATA_ROWS=$((INVOICE_ROWS - 1))

echo "✓ Created output/invoices.csv ($INVOICE_DATA_ROWS invoices)"

# ============================================
# Merge Line Items
# ============================================
echo "Merging line items..."

# Get header from first items file
FIRST_ITEMS=$(find output/individual -name "invoice_*_items.csv" | sort | head -1)

if [ -z "$FIRST_ITEMS" ]; then
    echo "WARNING: No line item CSV files found"
    echo "invoice_id,line_number,product_name,category,sub_category,product_id,quantity,unit_cost,amount" > output/line_items.csv
else
    # Write header to output file
    head -1 "$FIRST_ITEMS" > output/line_items.csv

    # Append all data rows (skip headers)
    find output/individual -name "invoice_*_items.csv" | sort | while read file; do
        tail -n +2 "$file" >> output/line_items.csv
    done
fi

# Count result rows
ITEMS_ROWS=$(wc -l < output/line_items.csv | tr -d ' ')
ITEMS_DATA_ROWS=$((ITEMS_ROWS - 1))

echo "✓ Created output/line_items.csv ($ITEMS_DATA_ROWS line items)"

# ============================================
# Validation
# ============================================
echo ""
echo "Validation:"

# Check invoice count matches
if [ "$INVOICE_DATA_ROWS" -eq "$INVOICE_FILES" ]; then
    echo "✓ Invoice count matches: $INVOICE_DATA_ROWS invoices"
else
    echo "⚠ WARNING: Invoice count mismatch (expected $INVOICE_FILES, got $INVOICE_DATA_ROWS)"
fi

# Check for duplicate invoice IDs
UNIQUE_IDS=$(tail -n +2 output/invoices.csv | cut -d, -f1 | sort -u | wc -l | tr -d ' ')
if [ "$UNIQUE_IDS" -eq "$INVOICE_DATA_ROWS" ]; then
    echo "✓ All invoice IDs are unique"
else
    echo "⚠ WARNING: Found duplicate invoice IDs ($UNIQUE_IDS unique out of $INVOICE_DATA_ROWS)"
fi

# Check foreign key integrity
if [ "$ITEMS_DATA_ROWS" -gt 0 ]; then
    ORPHANED=$(comm -23 \
        <(tail -n +2 output/line_items.csv | cut -d, -f1 | sort -u) \
        <(tail -n +2 output/invoices.csv | cut -d, -f1 | sort -u) | wc -l | tr -d ' ')

    if [ "$ORPHANED" -eq 0 ]; then
        echo "✓ All line items reference valid invoices"
    else
        echo "⚠ WARNING: Found $ORPHANED orphaned line items (no matching invoice)"
    fi
fi

# Calculate statistics
if [ "$INVOICE_DATA_ROWS" -gt 0 ]; then
    TOTAL_REVENUE=$(awk -F, 'NR>1 {sum+=$14} END {printf "%.2f", sum}' output/invoices.csv)
    AVG_ORDER=$(awk -F, 'NR>1 {sum+=$14; count++} END {printf "%.2f", sum/count}' output/invoices.csv)

    echo ""
    echo "Statistics:"
    echo "  Total Revenue: \$$TOTAL_REVENUE"
    echo "  Average Order: \$$AVG_ORDER"
    echo "  Avg Items per Invoice: $(awk "BEGIN {printf \"%.1f\", $ITEMS_DATA_ROWS / $INVOICE_DATA_ROWS}")"
fi

echo ""
echo "Merge complete!"
