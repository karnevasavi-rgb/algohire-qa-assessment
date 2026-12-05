# QA Take-home Assessment: Shady Meadows B&B + Restful-booker

**Candidate:** Vasavi Karne · **Role:** QA Engineer, Algohire Technologies
**Testing window:** 5–6 December 2026 (IST)

> **How to use this draft (delete this box before exporting to PDF)**
> - Sections marked **✍️ FILL** need your own testing results. Do not leave any placeholder text in the final PDF.
> - Sections marked **✅ DRAFT** are written. Read them, change anything that doesn't match what you saw on the site, and make sure you can explain every line in the interview.

---

## Test environment ✍️ FILL

| Item | Value |
|---|---|
| Website | https://automationintesting.online (public shared instance; not run locally) |
| API | https://restful-booker.herokuapp.com (docs: /apidoc/index.html) |
| SQL | db-fiddle.com, PostgreSQL 18: https://www.db-fiddle.com/f/3JtGxMBZNmWGV3Gd5waM91/0 |
| Browser | Chrome <version> (also Firefox <version> for compatibility checks) |
| OS / device | Windows <10/11>, laptop <resolution>; Chrome DevTools device mode for mobile |
| API tool | Postman <version> |
| Dates/times | 05-Dec-2026 <start>–<end> IST; 06-Dec-2026 <start>–<end> IST |

---

## Part 1: Product brief ✅ DRAFT (verify against the site)

### 1.1 What the product is
Shady Meadows is a small bed-and-breakfast website. Guests use the public site to see rooms, check availability, book a stay and contact the owner. The owner uses the admin area to manage rooms, see bookings on a calendar and read guest messages. The public site and admin area share one REST API, `/api/*` (room, booking, message, branding and auth services).

### 1.2 Users and their goals

| User | Main goals | What "good" looks like to them |
|---|---|---|
| **Guest (booker)** | Find a suitable room, see the price and availability, book specific dates | Correct price, no surprises, clear confirmation, never double-booked |
| **Enquirer** | Ask a question (parking, late check-in, groups) without booking | Message is delivered and they know it was sent |
| **Owner / admin** | Keep room details and prices correct, see who is arriving, answer messages | Admin changes appear on the public site straight away; every booking and message is visible |
| **Mobile / assistive-tech guest** | Book from a phone or with a screen reader / keyboard only | Layout works on small screens; form fields labelled; errors announced |

### 1.3 Core flows

```
GUEST
 Home ──► Room list ──► (pick dates) ──► Room page / calendar ──► Guest form ──► Confirmation
   │                                                        └─► Error (dates taken / invalid input)
   └──► Contact form ──► "Thanks for getting in touch" message

ADMIN
 /admin ──► Login ──► Rooms (create / edit / delete) ──► changes visible on public site
                 ├──► Report / calendar (bookings per room per day, edit/delete booking)
                 ├──► Messages (list, unread count, open = mark read, delete)
                 ├──► Branding (hotel name, logo, contact details shown on home page)
                 └──► Logout (session cookie cleared)
```
✍️ Check menu names, button labels and URLs match what you saw, and fix them if not.

### 1.4 Top 5 risks (ranked)

| # | Risk | Why it hurts | How I'd test it |
|---|---|---|---|
| 1 | **Double booking**: two guests confirmed for the same room on the same night | A guest arrives with no room. This means refunds, bad reviews and lost trust, and the owner can't fix it on the night | Overlapping and adjacent date ranges via UI and API; same request twice quickly |
| 2 | **Wrong price or total**: displayed price, booked total and admin price disagree | Direct revenue loss, or overcharging the guest (a legal/complaint risk) | Change price in admin → check public site and API; compare nights × price |
| 3 | **Booking accepted but invalid or lost**: past dates, checkout before checkin, booking not visible in admin | The owner doesn't know a guest is coming, or the calendar shows impossible stays | Boundary dates; confirm every booking appears in the admin report |
| 4 | **Admin area or API not protected**: actions possible without login or after logout | Anyone could delete rooms or bookings or read guests' personal data | Call admin endpoints without a cookie; Back button after logout |
| 5 | **Guest messages lost or unread state wrong** | Enquiries are the owner's sales channel. A missed message is a missed booking | Send message → appears in admin → unread count → mark read |

### 1.5 Assumptions
- The shared public instance is the system under test. Data resets regularly, and other testers change it at the same time.
- A stay occupies nights from check-in up to but not including check-out, so the checkout day is free for a new arrival.
- Prices are per night, for the whole room (not per person), in one currency.
- There is one owner role. No guest accounts or online payment are in scope.
- The admin credentials published on the site are intended for testers.

### 1.6 Questions for the product owner
1. Are same-day bookings allowed? What is the minimum and maximum stay?
2. Should a booking be possible for past dates or today?
3. What should happen when two guests try to book the same room at the same moment?
4. Is there a maximum number of guests per room, and should the form enforce it?
5. When the owner changes a room price, should existing bookings keep the old price?
6. Is the guest told by email when they book? Is the owner notified of new bookings or messages?
7. Which browsers and devices must be supported? Is there an accessibility target (WCAG 2.1 AA)?
8. How long are guest messages and personal data kept (data retention)?

---

## Part 2: Exploratory testing ✍️ FILL (charters drafted)

Each session was time-boxed. Notes were taken live, and evidence is in `evidence/` named `EXP-<session>-<n>`.

### Session A: Booking rules (public site)
- **Charter:** Explore the booking flow with boundary and state-based thinking, to discover whether invalid or conflicting stays can be booked.
- **Heuristic:** Boundary values (dates, field lengths) + state transitions (available → booked → available after reset).
- **Time box:** <start>–<end> (<n> min)
- **What I tried:** ✍️ e.g. past dates; check-in = check-out; 1-night and 30-night stays; overlapping and adjacent ranges; empty, too-short and too-long names; special characters/emoji; phone with letters; double-clicking Reserve; refresh mid-flow; Back after confirming
- **What I saw / what surprised me:** ✍️
- **Bugs and questions raised:** ✍️ (link BUG-ids)
- **Covered / consciously skipped:** ✍️ e.g. skipped payment (not in product) and load (forbidden by the rules)

### Session B: Admin area and its effect on the public site
- **Charter:** Explore room, booking and message management as the owner, to discover whether admin changes are saved, validated and reflected on the public site.
- **Heuristic:** CRUD tour + SFDIPOT (Function, Data, Interfaces) + "admin ↔ public" consistency.
- **Time box:** <start>–<end>
- **What I tried:** ✍️ create room with duplicate number / zero / negative / huge price; edit price and check public page; delete a room that has bookings; booking edits in the report calendar; message read/unread count; logout then Back; open admin URL in a private window
- **What I saw / what surprised me:** ✍️
- **Bugs and questions raised:** ✍️
- **Covered / consciously skipped:** ✍️ e.g. did not change branding (shared environment)

### Session C: Screen vs API (DevTools)
- **Charter:** Use Chrome DevTools (Network tab) to compare what the UI shows with what the API returns, and to find logic that is enforced only in the browser.
- **Heuristic:** Interfaces/consistency oracle: the screen, API response and admin view should agree.
- **Time box:** <start>–<end>
- **What I tried:** ✍️ compare room price, type and features on screen vs `/api/room` JSON; compare error text on screen vs API error body; check status codes on validation errors; check that the booking POST payload matches the form; look for cached or stale data after an admin edit
- **What I saw / what surprised me:** ✍️
- **Bugs and questions raised:** ✍️
- **Covered / consciously skipped:** ✍️

---

## Part 3: Test cases
See `test-cases/test-cases.csv`: 35 cases across UI, UX, Functional, Negative/Edge, Integration and Non-functional layers, with the 8 automation candidates marked and justified.

---

## Part 4: API testing (Restful-booker)

Collection: `api/collection.json` (tokens removed). Environment: `api/environment.json` (secrets blank).

### 4.1 Coverage ✍️ FILL counts after running
| Category | Requests |
|---|---|
| Positive | <n> |
| Negative | <n> |
| Edge | <n> |
| Authentication / permission | <n> |
| Chained flow | 7 (auth → create → get → put → patch → delete → get 404) |

### 4.2 Chained flow and assertions
1. `POST /auth` → saves `{{token}}`. Asserts: 200, `token` is a non-empty string, `Content-Type` is JSON, response time < 2000 ms
2. `POST /booking` → saves `{{bookingId}}`. Asserts: 200, body echoes every field sent, `bookingid` is a number
3. `GET /booking/{{bookingId}}`. Asserts: 200, data equals what was created
4. `PUT /booking/{{bookingId}}` (Cookie token). Asserts: 200, every field replaced
5. `PATCH /booking/{{bookingId}}` (Basic auth). Asserts: 200, only the patched fields changed, others unchanged
6. `DELETE /booking/{{bookingId}}`. Asserts the actual status code (see 4.4) and records it
7. `GET /booking/{{bookingId}}`. Asserts: 404, booking is gone

Test data is unique per run (random first name plus future dates), so the flow survives data resets and other testers' activity.

### 4.3 Authentication ✍️ FILL results (claims to verify)
| Scenario | How I checked | Expected (docs) | Actual |
|---|---|---|---|
| `POST /auth` valid credentials | request #… | 200 + token | ✍️ |
| `POST /auth` wrong password | request #… | an error | ✍️ (status code + body) |
| `POST /auth` empty body | request #… | an error | ✍️ |
| PUT with `Cookie: token=<valid>` | request #… | 200 | ✍️ |
| PUT with `Authorization: Basic <base64 admin:password123>` | request #… | 200 | ✍️ |
| PUT with no credentials | request #… | 403 | ✍️ |
| PUT with invalid/expired token | request #… | 403 | ✍️ |
| Token sent as `Authorization: Bearer <token>` (wrong place) | request #… | not documented | ✍️ |
| Token sent on public `GET /booking` (not needed) | request #… | ignored | ✍️ |
| DELETE with no credentials | request #… | 403 | ✍️ |

**Summary:** ✍️ In 3–5 sentences, cover how many ways credentials are accepted, what happens when they are missing or wrong, and whether 401 or 403 is used correctly.

### 4.4 Differences between API behaviour and its documentation ✍️ FILL (minimum 3, with evidence)
Ideas to check (verify each one yourself and only report what you actually observe):
- the status code `DELETE /booking/{id}` returns, vs a normal REST convention / the docs
- the status code `GET /ping` returns
- `POST /auth` with bad credentials: is the status code an error status?
- `POST /booking` with a missing required field or wrong type (`"totalprice":"abc"`): a 4xx, or a 500?
- `GET /booking?checkin=...&checkout=...` filter: does it filter the way the docs describe?
- `PATCH` with an unknown field or invalid date format

| # | Endpoint | Docs say | API actually does | Evidence |
|---|---|---|---|---|
| D1 | ✍️ | | | `evidence/API-D1.png` |
| D2 | | | | |
| D3 | | | | |

### 4.5 Website vs its own API ✍️ FILL
1. Made a booking in the browser and captured the `POST /api/booking` request in DevTools (Copy as cURL) → imported into Postman.
2. Replayed and varied it:

| Variation | Website allows? | API response | Problem? |
|---|---|---|---|
| Checkout before checkin | ✍️ | ✍️ | |
| Past dates | | | |
| Empty / 1-char first name | | | |
| Very long name (>100 chars) | | | |
| Invalid email / phone with letters | | | |
| Same dates as an existing booking | | | |
| Non-existent room id | | | |

---

## Part 5: SQL data verification (summary)
Full queries, with a one-line explanation each, are in `sql/queries.sql`. Outputs below were produced on PostgreSQL 18. The full output of every query is in `evidence/SQL-output.txt`, and the fiddle can be rerun at https://www.db-fiddle.com/f/3JtGxMBZNmWGV3Gd5waM91/0.

### 5.1 Required queries (key results)
- **Q1 confirmed bookings per room:** all 7 rooms listed. Rooms 5 and 7 show 0. Room 4 shows 2 bookings / 40,500 with a case-insensitive match, but only 1 / 19,500 with a strict match, because booking 8's status is `'Confirmed'`. A report would silently lose 21,000 of revenue.
- **Q2 guests with >1 booking:** guests 1, 2 and 6 (2 each). Grouped by lower-cased email, Rahul Verma (ids 1 and 4) actually has 3 bookings.
- **Q3 free 12 → 14 March:** rooms 2, 3, 4, 5, 7. Room 3 counts as free because booking 9 is cancelled. Rooms 5 and 7 are "free" but have no valid price, so they shouldn't be sellable.
- **Q4 nights in March:** room 1 = 7 nights, which is impossible because those stays only span 5 nights (10 → 15 March). It comes from the double booking. Room 2 = 3, room 4 = 3, room 6 = 1, others 0.

### 5.2 Data audit

| # | Problem | Rows | Likely application bug | Constraint that prevents it |
|---|---|---|---|---|
| A1 | Checkout before checkin | booking 3 | No server-side date validation | `CHECK (checkout > checkin)` |
| A2 | Zero-night stay charged 3,800 | booking 4 | Validation uses `>=` not `>` | `CHECK (checkout > checkin)` |
| A3 | Booking for non-existent room 9 | booking 6 | Room id from client not validated / room deleted | `FOREIGN KEY room_id` |
| A4 | Booking for non-existent guest 42 | booking 7 | Guest deleted/merged without cascade | `FOREIGN KEY guest_id` |
| A5 | Status `'Confirmed'` vs `'confirmed'` | booking 8 | Free-text status from another screen | `CHECK (status IN (...))` / ENUM |
| A6 | **Double booking** room 1, 12–14 Mar | bookings 1 & 2 | No availability check / race condition | `EXCLUDE USING gist (room_id WITH =, daterange WITH &&)` |
| A7 | Duplicate room number 101 | rooms 1 & 6 | Admin create-room has no uniqueness check | `UNIQUE (room_number)` |
| A8 | Price NULL / 0 | rooms 5, 7 | Optional price field defaulting | `NOT NULL CHECK (price_per_night > 0)` |
| A9 | Duplicate guest (email case, same phone) | guests 1 & 4 | Case-sensitive email lookup | `UNIQUE INDEX ON guests (LOWER(email))` |
| A10 | Invalid email; missing phone | guest 5; guest 3 | No format validation | `CHECK (email ~ regex)`, `NOT NULL` |
| A11 | Total ≠ nights × price | bookings 3, 4, 8 | Price trusted from client / stale price | Compute server-side; store unit price on booking |
| A12 | **Booking charged twice** | booking 2 (2 × 7,500) | Retry/double-click without idempotency | Idempotency key; partial unique index |
| A13 | Captured ≠ total | booking 2 (15,000 vs 7,500), 8 (25,000 vs 21,000) | Amount from stale quote | Reconciliation; amount read from booking |
| A14 | Payment for non-existent booking 15 | payment 7 | Booking rolled back after charge | `FOREIGN KEY booking_id` |
| A15 | Cancelled booking still charged, no refund | booking 9 | Cancel flow doesn't refund | Cancel + refund in one transaction |
| A16 | `depositpaid = TRUE` without captured payment | bookings 7, 11 (payment failed) | Flag set before payment result | Derive from payments table |
| A17 | Payment before booking existed | payment 9 / booking 6 | Clock/timezone mismatch between services | DB server time; trigger check |
| A18 | Booking created after stay ended | booking 5 | No "checkin in future" rule | App rule / trigger |
| A19 | Message from non-existent guest 99 | message 3 | Orphaned on guest delete | `FOREIGN KEY guest_id` |

### 5.3 From data to API ✍️ FILL
| Data problem | Request sent to Restful-booker | Response | Conclusion |
|---|---|---|---|
| A1 checkout before checkin | `POST /booking` with `"checkin":"2026-03-05","checkout":"2026-03-03"` | ✍️ | ✍️ |
| A8/A11 zero or negative price | `POST /booking` with `"totalprice":0` (and `-100`) | ✍️ | ✍️ |

### 5.4 Most serious data problem
See **BUG-DATA-01** in Part 6.

---

## Part 6: Bug reports

**Severity** is the impact on the user or business (Critical / High / Medium / Low). **Priority** is how soon it should be fixed (P1–P4).
**Kind:** Functional bug · UX · Accessibility · Documentation mismatch · Data problem.
Required mix: ≥2 API, ≥1 data, ≥2 non-obvious (state, admin ↔ public, UI ↔ API). At least 8 in total.

### Summary ✍️ FILL
| ID | Title | Kind | Source | Severity | Priority |
|---|---|---|---|---|---|
| BUG-DATA-01 | Same room confirmed for two guests on overlapping nights, and one booking charged twice | Data problem | Part 5 | Critical | P1 |
| BUG-DATA-02 | Bookings accepted with checkout before / equal to checkin | Data problem | Part 5 | High | P2 |
| BUG-API-01 | ✍️ | Documentation mismatch | Part 4 | | |
| BUG-API-02 | ✍️ | Functional | Part 4 | | |
| BUG-WEB-01 | ✍️ | | Part 2 | | |
| BUG-WEB-02 | ✍️ (admin ↔ public) | | Part 2 | | |
| BUG-WEB-03 | ✍️ (UI ↔ API) | | Part 2/4 | | |
| BUG-WEB-04 | ✍️ (accessibility / UX) | | Part 2 | | |

### BUG-DATA-01: Same room confirmed for two guests on overlapping nights; one of them charged twice ✅ DRAFT
- **Kind:** Data problem · **Source:** Part 5 audit (A6, A12, A13)
- **Environment:** PostgreSQL on db-fiddle.com, provided booking dataset, "now" = 2026-03-01 00:00
- **Steps to reproduce:**
  1. Load the provided schema and data.
  2. Run the overlap query (A6) and the duplicate-payment query (A12) from `sql/queries.sql`.
- **Actual:**
  - Room 1 (no. 101) has booking 1 (Rahul Verma, 10 → 14 Mar) and booking 2 (Meera Nair, 12 → 15 Mar), both `confirmed`. The nights of 12 and 13 March are sold twice. Q4 reports 7 nights for room 1 within a 5-day span.
  - Booking 2 also has two captured charges of 7,500 at the same minute (payments 2 and 3), so 15,000 was taken for a 7,500 booking.
- **Expected:** At most one non-cancelled booking per room per night, and at most one captured charge per booking. **Source of expectation:** the basic business rule of a hotel (a room can't hold two parties), the product's own availability check on the public site, and the booking's `totalprice` field.
- **Severity:** Critical. A guest arrives to an occupied room, and another guest is overcharged 7,500. This causes direct financial and reputational damage and needs manual refunds.
- **Priority:** P1. It hits the core flow (booking and payment), it can happen again with every concurrent booking, and it's not visible to the owner until the guest arrives.
- **Evidence:** `evidence/SQL-output.txt` (queries A6, A12, A13), fiddle: https://www.db-fiddle.com/f/3JtGxMBZNmWGV3Gd5waM91/0
  ```
   booking_a | booking_b | room_id |    a_in    |   a_out    |    b_in    |   b_out
  -----------+-----------+---------+------------+------------+------------+------------
           1 |         2 |       1 | 2026-03-10 | 2026-03-14 | 2026-03-12 | 2026-03-15

   booking_id | captured_charges | total_captured
  ------------+------------------+----------------
            2 |                2 |          15000
  ```
- **Suggested fix:** Server-side availability check inside a transaction, plus a DB exclusion constraint on `(room_id, daterange(checkin, checkout))` for non-cancelled bookings. Add an idempotency key on payment capture, plus a unique partial index allowing one captured charge per booking. Refund the duplicate charge.

### BUG-DATA-02: Bookings stored with checkout before or equal to checkin, and still priced ✅ DRAFT
- **Kind:** Data problem · **Source:** Part 5 (A1, A2, A11)
- **Environment:** as above
- **Steps:** Run A1 and A2.
- **Actual:** Booking 3: checkin 2026-03-05, checkout 2026-03-03 (−2 nights), totalprice 8,000. Booking 4: checkin = checkout = 2026-03-20 (0 nights), totalprice 3,800.
- **Expected:** checkout strictly after checkin, and total = nights × price. Source: the meaning of a stay, and the pricing rule implied by `price_per_night`.
- **Severity:** High. Guests are charged for impossible stays, and occupancy and revenue reports are wrong. **Priority:** P2. Data is corrupt, but the guest can be refunded manually.
- **Evidence:** `evidence/SQL-output.txt` (queries A1, A2, A11). ✍️ Add the result of the same request against Restful-booker from 5.3.

### BUG-API-01 … BUG-WEB-04 ✍️ FILL using this template
- **Title:**
- **Kind:** · **Source:**
- **Environment:** browser/version, OS, device, date & time (IST), URL
- **Steps to reproduce:** 1. … 2. … 3. …
- **Actual result:**
- **Expected result (and source of the expectation):** docs page / UI rule / HTTP standard (RFC 9110) / WCAG criterion / common sense for a hotel
- **Severity + reason:**
- **Priority + reason:**
- **Evidence:** `evidence/BUG-xxx-*.png` + request/response

---

## Part 7: Test strategy and improvements ✅ DRAFT

### 7.1 Test pyramid
```
            ▲  Manual exploratory (charters per release, ~10%)
           ███  UI end-to-end (~10%): 5–8 critical journeys only
         ███████  API / contract (~30%): every endpoint, auth, validation, cross-service flows
     █████████████  Unit (~50%): date & price rules, validation, availability logic
```
- **Unit:** the riskiest logic (date overlap, nights × price, field validation) is pure logic. Unit tests are fast and cheap, and cover every boundary.
- **API:** the website trusts the API. Testing validation and auth at the API catches bugs that UI-only tests miss (Part 4.5), and API tests are about 10× faster and less flaky than UI tests.
- **UI E2E:** only journeys a guest or owner must never lose: book a room, contact owner, admin login, create/edit room shows on public site. These prove the parts work together.
- **Exploratory:** new features, UX, accessibility and "what if" questions that scripts can't think of.

### 7.2 Smoke suite (every deploy, < 5 min)
1. Home page loads with rooms (UI + `GET /api/room` 200)
2. Guest can complete a booking for future dates
3. Contact form submits
4. Admin can log in and sees rooms, bookings and messages
5. Restful-booker: auth → create → get booking

### 7.3 Regression suite (nightly / before release)
All smoke tests, plus booking boundaries (past, same-day, overlap, adjacent), form validation, admin CRUD with public-site check, message read/unread, auth negative cases, full API chained flow, the API ↔ UI validation parity tests, the accessibility scan (axe) on main pages, and cross-browser runs (Chrome, Firefox, mobile viewport).

### 7.4 Release checklist
- [ ] All P0/P1 test cases pass; no open Critical/High bugs (or a signed-off exception)
- [ ] Smoke suite green on staging and again on production after deploy
- [ ] Booking and payment double-checks: no overlap, totals correct
- [ ] Admin auth checked (logged-out access blocked)
- [ ] DB migrations applied; rollback plan ready
- [ ] Accessibility scan: no new serious violations
- [ ] Release notes and known issues shared with the owner

### 7.5 Test data and flaky tests in a shared, resetting environment
- **Each test creates its own data** (unique names like `QA-<timestamp>`, dates far in the future) and never relies on pre-existing IDs.
- **Clean up after itself** (delete created bookings and rooms) so others aren't affected.
- **Assert on own data only**: e.g. "my booking is in the list", not "the list has 10 items".
- **Retries only for environment errors** (5xx, timeouts), at most once, and logged. Never retry on assertion failures.
- **Flaky test quarantine:** a test that fails without a code change is tagged and moved to a separate job, and a ticket is raised with its failure history. It goes back when it has been stable for 20 runs.
- Stable locators (`data-testid`, roles/labels), explicit waits on network/elements (no `sleep`), and a health check before the suite that skips with a clear message if the environment is down or mid-reset.

### 7.6 Three quality measures to track first
1. **Escaped defects by severity** (bugs found in production vs before release). This is the real measure of whether testing protects guests.
2. **Automated suite pass rate and flaky-test rate.** Low trust in the suite means people ignore failures.
3. **Coverage of critical risks**: % of the top-10 risks with an automated API/E2E check. It's more meaningful than line coverage for a small team.

### 7.7 Five improvements (prioritised)

| # | Problem | Change | Effort | Value |
|---|---|---|---|---|
| 1 | API accepts data the UI blocks (invalid dates, overlap) | Move all booking validation to the server, with DB constraints (exclusion, FK, CHECK) | Medium | Very high: stops double bookings and corrupt data |
| 2 | No automated safety net | API chained-flow tests + 5 UI smoke tests in CI on every PR | Low–Medium | High |
| 3 | Inconsistent/incorrect HTTP status codes and docs | Align codes (400/401/403/404/201/204) and generate docs from the code (OpenAPI) | Low | Medium–High: fewer integration bugs |
| 4 | Accessibility gaps | Add axe checks to CI; label form fields; error messages linked to fields | Low | Medium (also a legal requirement for government clients) |
| 5 | Payments/bookings drift | Nightly reconciliation report (bookings vs payments, overlaps, orphans) using the Part 5 queries | Low | Medium: catches problems before guests do |

---

## Appendix: AI usage
AI (Claude) was used to set up the repository, draft templates, and draft the SQL queries and test strategy. I ran every query, request and test myself, compared outputs against my own expectations, and edited the text to match what I observed. All findings and evidence come from my own testing.
