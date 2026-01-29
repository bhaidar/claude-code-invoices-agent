---
name: process-invoices
description: Process all invoices in parallel (1 agent per PDF)
---

# Process Invoices Command

Orchestrates parallel processing of all invoice PDFs in the `invoices/` directory.

## What You Do

### Phase 1: Discovery & Setup

1. **Scan for PDFs**
   ```bash
   find invoices/ -name "*.pdf" -type f | sort
   ```
   Count total PDFs found. Show count to user.

2. **Initialize Output Files**
   ```bash
   # Create directories
   mkdir -p output/completed logs

   # Initialize CSV files with headers
   echo "invoice_id,row_id,order_date,ship_mode,customer_name,postal_code,city,state,country,subtotal,discount_percent,discount_amount,shipping_fee,total_amount_payable,order_id,source_file,processed_at,status" > output/invoices.csv

   echo "invoice_id,line_number,product_name,category,sub_category,product_id,quantity,unit_cost,amount" > output/line_items.csv
   ```

3. **Clean Previous Markers**
   ```bash
   rm -f output/completed/*.done output/completed/*.error
   ```

### Phase 2: Spawn Background Agents

For EACH PDF file found:

```
Use the Task tool with:
- subagent_type: "invoice-processor"
- prompt: "Process invoice: [PDF_PATH]"
- run_in_background: true
- model: "haiku"
```

**CRITICAL**: Spawn ALL agents in a SINGLE message by making multiple Task tool calls.

Example for 3 PDFs (scale this to ALL PDFs found):
```
[Call Task tool for PDF 1]
[Call Task tool for PDF 2]
[Call Task tool for PDF 3]
... continue for all PDFs
```

This spawns all agents simultaneously for maximum parallelization.

### Phase 3: Monitor Progress

After spawning agents:

1. **Display Initial Status**
   ```
   Spawned [N] background agents to process invoices...

   Monitor progress:
     watch -n 5 'ls output/completed/*.done 2>/dev/null | wc -l'

   Or check:
     /tasks
   ```

2. **Wait for Completion**
   Poll completion markers every 10 seconds:
   ```bash
   TOTAL_PDFS=14  # Set this to actual count

   while true; do
     COMPLETED=$(ls output/completed/*.done 2>/dev/null | wc -l | tr -d ' ')
     ERRORS=$(ls output/completed/*.error 2>/dev/null | wc -l | tr -d ' ')
     DONE=$((COMPLETED + ERRORS))

     echo "Progress: $COMPLETED successful, $ERRORS errors ($DONE/$TOTAL_PDFS total)"

     if [ "$DONE" -ge "$TOTAL_PDFS" ]; then
       echo "✓ All PDFs processed!"
       break
     fi

     sleep 10
   done
   ```

3. **Timeout Protection**
   Stop waiting after 5 minutes:
   ```bash
   timeout 300 bash -c 'while [ ... ]; do sleep 10; done' || echo "⚠ Timeout reached"
   ```

### Phase 4: Display Summary

When all agents complete:

1. **Count Results**
   ```bash
   # Count invoice rows (should = total PDFs + 1 header)
   INVOICE_COUNT=$(tail -n +2 output/invoices.csv | wc -l | tr -d ' ')

   # Count line item rows
   ITEMS_COUNT=$(tail -n +2 output/line_items.csv | wc -l | tr -d ' ')

   # Count errors
   ERROR_COUNT=$(ls output/completed/*.error 2>/dev/null | wc -l | tr -d ' ')

   # Calculate revenue
   TOTAL_REVENUE=$(awk -F, 'NR>1 {sum+=$14} END {printf "%.2f", sum}' output/invoices.csv)
   ```

2. **Show Summary**
   ```
   ✓ Processing complete!

   Summary:
   - Total PDFs: [N]
   - Successfully processed: [N - errors]
   - Failed: [errors]
   - Total invoices: [invoice_count]
   - Total line items: [items_count]
   - Total revenue: $[total_revenue]

   Output files:
   - output/invoices.csv ([invoice_count] rows)
   - output/line_items.csv ([items_count] rows)
   - logs/errors.log (if any errors)

   Completion markers: output/completed/ ([N] .done files)
   ```

### Sample Queries

Provide helpful analysis commands:
```bash
# Top 10 customers by order count
cut -d, -f5 output/invoices.csv | tail -n +2 | sort | uniq -c | sort -rn | head -10

# Total revenue
awk -F, 'NR>1 {sum+=$14} END {printf "Total Revenue: $%.2f\n", sum}' output/invoices.csv

# Products by category
cut -d, -f4 output/line_items.csv | tail -n +2 | sort | uniq -c | sort -rn

# Average order value
awk -F, 'NR>1 {sum+=$14; count++} END {printf "Average Order: $%.2f\n", sum/count}' output/invoices.csv
```

## Error Handling

- If scan finds 0 PDFs: Display error "No PDF files found in invoices/ directory"
- If processing times out: Display partial results and suggest checking `/tasks`
- If any PDFs have `.error` markers: List them and show `logs/errors.log` contents

## Performance Notes

- Target: 1-2 minutes for 14 invoices (with parallelization)
- Each agent processes 1 PDF in ~5-10 seconds
- System handles agent scheduling automatically
- Spawn all agents at once for maximum speed
- Direct CSV append eliminates merge step

## Implementation Checklist

- [ ] Find all PDFs in invoices/ directory
- [ ] Initialize CSV files with headers
- [ ] Create output/completed directory
- [ ] Clean previous completion markers
- [ ] Spawn N background agents (1 per PDF) in parallel
- [ ] Display monitoring instructions
- [ ] Wait for all agents to complete (with timeout)
- [ ] Display summary statistics
- [ ] Provide sample analysis queries

## Example Output

```
Found 14 PDF files in invoices/ directory
✓ Initialized output/invoices.csv
✓ Initialized output/line_items.csv
✓ Created output/completed directory

Spawning 14 background agents...
✓ All agents spawned successfully

Monitor progress:
  watch -n 5 'ls output/completed/*.done 2>/dev/null | wc -l'

Or check background tasks:
  /tasks

Waiting for agents to complete...
Progress: 4 successful, 0 errors (4/14 total)
Progress: 9 successful, 0 errors (9/14 total)
Progress: 14 successful, 0 errors (14/14 total)
✓ All PDFs processed!

Processing complete!

Summary:
- Total PDFs: 14
- Successfully processed: 14
- Failed: 0
- Total invoices: 14
- Total line items: 42
- Total revenue: $12,345.67

Output files:
- output/invoices.csv (14 rows + header)
- output/line_items.csv (42 rows + header)

Completion markers: output/completed/ (14 .done files)

Try these analysis queries:
  # Top customers
  cut -d, -f5 output/invoices.csv | tail -n +2 | sort | uniq -c | sort -rn | head -10

  # Products by category
  cut -d, -f4 output/line_items.csv | tail -n +2 | sort | uniq -c
```

Start by scanning the invoices directory and initializing the processing pipeline!
