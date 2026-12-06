# Algohire QA Engineer – Take-home Assessment

**Candidate:** Vasavi Karne
**Walkthrough video (≤ 3 min):** https://www.loom.com/share/58abf4e73dc74ab5b4ca09f99692deea

## Index
| # | Deliverable | Location |
|---|---|---|
| 1 | Report – Parts 1, 2, 4, 6, 7 (+ Part 5 summary) | [report/report.pdf](report/report.pdf) |
| 2 | Test cases – 35 cases, 8 marked for automation (Part 3) | [test-cases/test-cases.xlsx](test-cases/test-cases.xlsx) · [.csv](test-cases/test-cases.csv) |
| 3 | Postman collection + environment (tokens removed) (Part 4) | [api/](api/) |
| 4 | SQL queries with explanations (Part 5) | [sql/queries.sql](sql/queries.sql) |
| 5 | Evidence – screenshots, requests/responses, query outputs | [evidence/](evidence/) |
| 6 | Automation (bonus): 3 Playwright tests | [automation/](automation/) |

## Scope
- **Website:** https://automationintesting.online – public booking site and admin area (shared public instance, not run locally)
- **API:** https://restful-booker.herokuapp.com
- **Data:** provided booking dataset on PostgreSQL (db-fiddle.com)
- **Out of scope:** load/performance testing, security attacks, changing shared branding settings

## Environment
| Item | Value |
|---|---|
| OS / device | Ubuntu Linux (kernel 6.8), laptop |
| Browser | Google Chrome 158.0.8127.107, DevTools open; Chrome device mode for mobile (Responsive 400px, iPhone 16 Pro Max, Galaxy Z Fold 6) |
| API tools | Postman 10.24.26 (Collection Runner) and newman 5.3.2 (CLI run log in [evidence/API-run-output.txt](evidence/API-run-output.txt)) |
| SQL fiddle | https://www.db-fiddle.com/f/3JtGxMBZNmWGV3Gd5waM91/0 (schema + queries, re-runnable) |
| SQL output | [evidence/SQL-output.txt](evidence/SQL-output.txt): every query with its result, produced by running `sql/queries.sql` with psql on PostgreSQL 18.7 |
| Automation | Playwright 1.65 on Node 22, installed Chrome ([automation/README.md](automation/README.md)) |
| Test dates | 05-Dec-2026 12:40 – 14:13 IST (website), 05-Dec 23:45 – 06-Dec 00:00 IST (API), 06-Dec (automation) |

## Key results
- 35 test cases: 14 pass, 16 fail, 3 partial, 2 not run.
- 19 bug reports (16 website/data + 3 API). The most serious:
  - editing a room price rewrites existing bookings
  - a room with bookings can be deleted
  - the booking API accepts past dates, non-existent rooms and a guest-set `depositpaid`
  - the dataset has a double-booked room with a duplicate charge
- Postman: 34 requests, 82 assertions, 11 failing on purpose. Each failure is a finding described in Part 4.

## How to run
- **Postman:** import `api/collection.json` and `api/environment.json`, then fill `username` / `password` in the environment's *Current value* (the restful-booker docs list them). Run the collection in order.
- **newman:** `npx newman run api/collection.json -e api/environment.json --env-var username=<user> --env-var password=<password>`
- **SQL:** open the fiddle link above, or run `sql/queries.sql` with psql.
- **Automation:** see [automation/README.md](automation/README.md).

## Evidence naming
`EXP-<session>-<n>` exploratory · `TC-<id>` test cases · `BUG-<id>` bug reports · `API-<id>` API · `SQL-<query>` SQL outputs

## AI usage (≤ 5 lines)
I used Claude to set up the repository structure and draft templates, SQL queries, Postman test scripts, the Playwright tests and the strategy section.
I ran every query, API request and test myself and checked each output against the data, the API docs and the website's behaviour.
All bugs and findings come from my own testing, with evidence in `evidence/`; I rewrote drafted text wherever it did not match what I observed.
