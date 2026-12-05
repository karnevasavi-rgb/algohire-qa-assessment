# Algohire QA Engineer – Take-home Assessment

**Candidate:** Vasavi Karne
**Walkthrough video (≤ 3 min):** <Google Drive / Loom link – view access on>

## Index
| # | Deliverable | Location |
|---|---|---|
| 1 | Report – Parts 1, 2, 4, 6, 7 (+ Part 5 summary) | [report/report.pdf](report/report.pdf) |
| 2 | Test cases – 35 cases, 8 marked for automation (Part 3) | [test-cases/test-cases.csv](test-cases/test-cases.csv) |
| 3 | Postman collection + environment (tokens removed) (Part 4) | [api/](api/) |
| 4 | SQL queries with explanations (Part 5) | [sql/queries.sql](sql/queries.sql) |
| 5 | Evidence – screenshots, requests/responses, query outputs | [evidence/](evidence/) |
| 6 | Automation (bonus) | [automation/](automation/) |

## Scope
- **Website:** https://automationintesting.online – public booking site and admin area (shared public instance, not run locally)
- **API:** https://restful-booker.herokuapp.com
- **Data:** provided booking dataset on PostgreSQL (db-fiddle.com)
- **Out of scope:** load/performance testing, security attacks, changing shared branding settings

## Environment
| Item | Value |
|---|---|
| OS / device | Windows <version>, laptop <resolution> |
| Browsers | Chrome <version>, Firefox <version>; Chrome DevTools mobile emulation |
| Tools | Postman <version>, db-fiddle (PostgreSQL 18), Playwright <version> |
| SQL fiddle | https://www.db-fiddle.com/f/3JtGxMBZNmWGV3Gd5waM91/0 (schema + queries, re-runnable) |
| SQL output | [evidence/SQL-output.txt](evidence/SQL-output.txt) – every query with its result, produced by running `sql/queries.sql` with psql on PostgreSQL 18.7 |
| Test dates | 5–6 December 2026, IST |

## Evidence naming
`EXP-<session>-<n>` exploratory · `TC-<id>` test cases · `BUG-<id>` bug reports · `API-<id>` API · `SQL-<query>` SQL outputs

## AI usage (≤ 5 lines)
I used Claude to set up the repository structure and draft templates, SQL queries, Postman test scripts and the strategy section.
I ran every query, API request and test myself and checked each output against the data, the API docs and the website's behaviour.
All bugs and findings come from my own testing, with evidence in `evidence/`; I rewrote drafted text wherever it did not match what I observed.
