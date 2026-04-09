# Spreadsheet Proficiency Solutions

This document details the logical approach and formulas required to solve the data challenges provided in separate worksheets.

## Task 1: Populate 'ticket_created_at' in Feedbacks table

**Problem:** Match `cms_id` in the `feedbacks` table with `cms_id` in the `ticket` table to fetch the `created_at` timestamp.

### Solution (Using INDEX/MATCH):
In the `feedbacks` table, assuming `cms_id` is in **Column A** and you want to fill **Column D** (`ticket_created_at`):

```excel
=INDEX(ticket!$B$2:$B$1000, MATCH(A2, ticket!$E$2:$E$1000, 0))
```

**Why this works:**
- `MATCH(A2, ticket!$E$2:$E$1000, 0)`: Searches for the `cms_id` from the current feedback row in the `ticket` table's `cms_id` column (Column E) and returns its relative row number.
- `INDEX(ticket!$B$2:$B$1000, ...)`: Goes to the `ticket` table's `created_at` column (Column B) and retrieves the value at that row number.
- *Senior Dev Tip:* `INDEX/MATCH` is preferred over `VLOOKUP` because it's more flexible (doesn't care if the lookup column is to the left or right of the result column) and generally faster on large datasets.

---

## Task 2: Outlet-wise Ticket Counts

**Problem:** Count tickets created and closed within specific windows.

### a. Created AND Closed on the SAME DAY

**Formula approach:**
Use a helper column or a Pivot Table calculation. If calculating via formula (assuming `created_at` is B and `closed_at` is C):

```excel
=SUMPRODUCT(--(INT(ticket!$B$2:$B$1000) = INT(ticket!$C$2:$C$1000)), --(ticket!$D$2:$D$1000 = "current_outlet_id"))
```

**Logic:**
- `INT(timestamp)`: Removes the time portion, leaving only the Date. 
- The comparison checks if the start date equals the end date.
- `SUMPRODUCT` acts as a multi-criteria aggregator.

### b. Created AND Closed in the SAME HOUR of the SAME DAY

**Formula approach:**
```excel
=SUMPRODUCT(--(TEXT(ticket!$B$2:$B$1000, "YYYYMMDDHH") = TEXT(ticket!$C$2:$C$1000, "YYYYMMDDHH")), --(ticket!$D$2:$D$1000 = "current_outlet_id"))
```

**Logic:**
- `TEXT(..., "YYYYMMDDHH")`: Converts the timestamp into a comparable string that includes the year, month, day, and hour. 
- If these match exactly, it means the ticket was opened and closed within the same 60-minute clock block.

---

## Best Practices for Reliability
1. **Absolute References:** Note the use of `$` (e.g., `$B$2:$B$1000`). This ensures formulas don't break when dragged down.
2. **Error Handling:** Use `IFERROR(formula, "")` to keep the sheets clean if a match isn't found.
3. **Data Formatting:** Ensure the timestamp columns in Excel/Sheets are formatted as "Date Time" values, otherwise, the `INT` and `TEXT` functions may fail.
