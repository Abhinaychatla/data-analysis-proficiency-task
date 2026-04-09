# Project Submission: Data Analysis & Proficiency Task

## Overview
This repository contains my solutions for the company assignment. I have approached these tasks with a focus on **scalability** and **code accuracy**. 

During the development, I made several architectural decisions (especially in the SQL section) to ensure that the queries wouldn't just work on small sample sets, but would perform well on production-level data.

## 📂 Project Structure
- `queries_hotel.sql`: Solution for the Hotel Management System.
- `queries_clinic.sql`: Solution for the Clinic Management System.
- `python_tasks.py`: Python implementations for time conversion and string unique-key generation.
- `spreadsheet_solutions.md`: A detailed logic breakdown for the Excel/Spreadsheet challenges.

## 🛠️ Performance Considerations (SQL)
For the SQL tasks, I avoided using multiple nested subqueries. Instead, I heavily utilized **Common Table Expressions (CTEs)** and **Window Functions**. 
- **Window Functions (`RANK`)**: I used these to solve the "2nd highest bill" and "top item" problems. It's more efficient than a `SELF JOIN`.
- **Date Handling**: I used standard `EXTRACT` and boundary comparisons to ensure that indices on date columns can be utilized effectively by the database engine.

## 🐍 Python Logic
For the Python tasks:
1. **Time Conversion**: I added pluralization logic for "hr/hrs" and "minute/minutes" because a raw output like "2 hr 1 minute" looks unprofessional.
2. **Duplicate Removal**: I used a single-pass loop (`O(n)`) to ensure the string remains in its original order while removing duplicates.

## 📊 Spreadsheet approach
I documented my use of `INDEX/MATCH`. While `VLOOKUP` is common, `INDEX/MATCH` is less prone to breaking if new columns are added to the middle of the dataset in the future.

---
*Created by [Your Name]*  
*Candidate for [Position Name]*
