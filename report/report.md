# QA Take-home Assessment: Shady Meadows B&B + Restful-booker

**Candidate:** Vasavi Karne · **Role:** QA Engineer, Algohire Technologies
**Testing window:** 5–6 December 2026 (IST)

---

## Test environment

| Item | Value |
|---|---|
| Website | https://automationintesting.online (shared public instance, not run locally) |
| API | https://restful-booker.herokuapp.com (docs: /apidoc/index.html) |
| SQL | db-fiddle.com, PostgreSQL 18: https://www.db-fiddle.com/f/3JtGxMBZNmWGV3Gd5waM91/0 |
| Browser | Google Chrome 158.0.8127.107 (DevTools Network tab open throughout) |
| OS / device | Ubuntu Linux, laptop; Chrome device mode for mobile (Responsive 400px, iPhone 16 Pro Max, Galaxy Z Fold 6) |
| API tool | Postman 10.24.26 (Collection Runner) |
| API CLI run | newman 5.3.2 (Node 14), log in `evidence/API-run-output.txt` |
| Dates / times | 05-Dec-2026 12:40 – 14:13 IST (website); 05-Dec-2026 23:45 – 23:55 IST (Postman Runner); 06-Dec-2026 00:00 IST (newman CLI run) |
| Note | The site reset its data at least twice during testing (~13:24 and ~13:37 IST); every test creates the data it needs |

---

## Part 1: Product Understanding

### 1. Product Overview

The website is an online booking platform for a hotel/B&B. It allows guests to view available rooms, check prices, make bookings and contact the property owner. It also provides an admin area where the owner or administrator can manage rooms, view booking information and respond to guest messages.

### 2. Types of Users and Their Goals

**1. Guest / Customer**
- Browse available rooms and view room details.
- Check room prices and availability.
- Book a room for selected dates.
- Contact the property regarding enquiries.

**2. Owner / Administrator**
- Access the admin dashboard.
- Add and manage room information.
- View booking reports and booking notifications.
- View messages submitted by guests.

**3. Potential Receptionist / Booking Staff**
- Assist guests with booking-related enquiries.
- Check booking information.
- Help manage guest reservations.

*Note: The receptionist role is an assumed user type and needs confirmation from the product owner.*

### 3. Core User Flows

**A. Browsing Rooms**
1. Guest opens the website.
2. Navigates to the Rooms section.
3. Views available room types, prices and amenities.
4. Selects a room using the Book Now option.

**B. Booking a Room**
1. Guest opens the booking section.
2. Selects check-in and check-out dates.
3. Clicks Check Availability.
4. Views availability information.
5. Proceeds with the booking.

**C. Contacting the Owner**
1. Guest navigates to the Contact section.
2. Enters name, email, phone number and message.
3. Clicks Submit.
4. The submitted message becomes available in the admin Messages section.

**D. Admin Management**
1. Admin logs into the dashboard.
2. Opens Rooms to view or manage room information.
3. Opens Reports to view booking information.
4. Opens Messages to view guest enquiries and booking notifications.

### 4. Top 5 Business and Guest Risks

| Rank | Risk | Business / Guest Impact |
|---|---|---|
| 1 | Incorrect room availability | Guests may book rooms that are already occupied, resulting in booking conflicts. |
| 2 | Booking submission failure | Guests may be unable to complete reservations, causing lost revenue. |
| 3 | Incorrect room prices | Guests may see or be charged incorrect amounts, causing financial and trust issues. |
| 4 | Contact form failure | Guest enquiries may not reach the owner, resulting in missed business opportunities. |
| 5 | Admin management failure | Owners may be unable to manage rooms, bookings or messages effectively. |

### 5. Assumptions

1. Room availability should be based on existing confirmed bookings.
2. A room should not be booked by multiple guests for overlapping dates.
3. Check-out dates should not count as occupied nights.
4. Guests should receive confirmation after successful booking.
5. Admin users should have permission to manage room and booking information.

### 6. Questions for the Product Owner

1. Can guests book rooms without creating an account?
2. Are bookings automatically confirmed or do they require admin approval?
3. Can guests cancel or modify their bookings?
4. How is room availability calculated?
5. Are room prices fixed or can they change based on dates?
6. What permissions do different admin users have?
7. Should guests receive booking confirmation through email?
8. What validations are required for the contact form?

---

## Part 2: Exploratory testing

Each session was time-boxed. Notes were taken live, and evidence is in `evidence/` named `EXP-<session>-<n>`.

### Session A: Booking rules (public site)
- **Charter:** Explore the booking and contact flows with boundary and state-based thinking, to find out whether invalid or conflicting stays can be booked.
- **Heuristic:** Boundary values (field lengths, dates) + state-based (available → booked → same dates again) + "interrupted / repeated action" (double-click).
- **Time box:** 05-Dec-2026, 12:40 – 13:22 IST (~42 min), Chrome 158 on Linux, DevTools Network tab open throughout.
- **What I tried:**
  - Contact form with a message under 20 characters, then a valid one
  - Check Availability for today/tomorrow and for 10–12 Dec
  - Booking form submitted empty
  - Field boundaries taken from the error messages: first name 2 vs 3 characters, phone 10 vs 11 digits
  - Email `abc` and `abcdefghijk`; phone made only of letters (`abcdefghijk`)
  - Past dates by editing the URL (1–3 Nov) and by clicking the calendar
  - Checkout before checkin by editing the URL (15 → 12 Mar 2027)
  - Booking the same room and dates a second time
  - Double-clicking Reserve Now
- **What I saw:**
  - Contact form rejects short messages (400, "Message must be between 20 and 2000 characters") and accepts valid ones.
  - Field length validation works at the boundaries (2 chars rejected / 3 accepted; 10 digits rejected / 11 accepted), and bad emails are rejected.
  - Past days are greyed out on the calendar and can't be clicked.
  - A phone number made only of letters is accepted, and the booking is confirmed (201).
  - With checkout before checkin in the URL, the price summary shows **£100 × -3 nights = £-300, Total £-260**, and the Reserve button stays active.
  - When the API answers **409** (dates already taken, or the invalid range), the whole page is replaced by **"This page couldn't load"**, with no message telling the guest what went wrong.
  - Double-clicking Reserve sends **two** booking requests (201 then 409). The server blocks the duplicate, but the button isn't disabled.
  - Error messages such as "size must be between 11 and 21" don't say which field they refer to, and they're shown in a box rather than next to the field.
  - The confirmation shows only the dates: no booking reference, name or total price. The booking request itself sends no price, while the page showed a total of £240.
  - `room1.jpg` returns 404 on every page. Broken room images all carry the alt text "Single Room", even on Double and Twin cards.
- **What surprised me:** the negative total (£-260) being shown as a normal price summary with an active Reserve button, and the whole page crashing on a 409 instead of a simple "these dates are not available" message.
- **Bugs and questions raised:** BUG-WEB-01 (negative price), BUG-WEB-02 (page crash on 409), BUG-WEB-03 (phone accepts letters), BUG-WEB-04 (error messages don't name the field), plus minor issues: button not disabled on double-click; no booking reference; wrong alt text. Questions: is the £240 total stored anywhere, given that no price is sent? Why does a Single room say "Max 2 Guests"?
- **Covered / consciously skipped:** covered the guest booking and contact flows on desktop Chrome. Skipped mobile layout and keyboard-only use (planned for the non-functional test cases), very long text (>100 chars) and special characters in names, and anything that would change shared data for other testers.

### Session B: Admin area and its effect on the public site
- **Charter:** Explore room, booking and message management as the owner, to find out whether admin changes are validated, saved and reflected on the public site.
- **Heuristic:** CRUD tour (create / read / update / delete each object) + SFDIPOT (Function, Data, Interfaces) + "admin ↔ public site" consistency oracle.
- **Time box:** 05-Dec-2026, 13:23 – 13:53 IST (~30 min; the shared data reset twice during the session, at ~13:24 and ~13:37), Chrome 158 on Linux; incognito window for the logged-out check.
- **What I tried:**
  - Log in as admin; check the Report calendar for 5 Dec
  - Create room 999 (Single, £100, all features); create room 999 again; price 0 and -50
  - Open room 999, see its booking, edit the room price 100 → 50
  - Read messages and watch the unread counter
  - Delete room 999 while it had a guest booking, then check the room page and the public site
  - Open `/admin/rooms` in an incognito window; log out and press Back
  - Create bookings as admin from the Report calendar (room 101 overlapping existing bookings; room 102 for 1–6 Dec, check-in in the past)
  - Create rooms with a 39-digit room number and with letters (`ABCHHJE`)
  - Open and delete messages
  - Branding: press Submit without changing anything
  - Mobile view (Chrome device mode: Responsive 400px, iPhone 16 Pro Max, Galaxy Z Fold 6) of the home page and admin rooms
- **What I saw:**
  - Price validation works: 0 and -50 are rejected with "must be greater than or equal to 1". The message doesn't name the field, though.
  - **A second room with the same number (999) was accepted.** Before the data reset, the list also had two rooms numbered 105 created by other testers. Room numbers aren't unique, so a guest or the owner can't tell the rooms apart. This matches audit A7 in the SQL data.
  - Within a minute of creating room 999, another tester's guest ("sarath hello") booked it for 5–6 Dec at £100.
  - **Changing the room price from 100 to 50 also changed the price of that existing booking to 50.** The booking row followed the room price while I was still typing, and kept 50 after Update. A guest's agreed price shouldn't change when the owner edits the room later.
  - **The room could be deleted while it had a confirmed booking, with no warning.** Straight after deleting, the room page showed blank details ("Room: undefined preview image") and the booking with price 0. After a reload the booking was gone, so the guest's booking disappeared silently.
  - The room image field points to an external URL (`https://www.mwtestconsultancy.co.uk/img/room1.jpg`), which explains the `room1.jpg` 404 seen on every public page in Session A.
  - The unread counter works (5 → 3 → 2 as messages are opened). Booking notifications ("You have a new booking!") are mixed in with guest enquiries in one inbox.
  - The message list layout breaks with long values: a long first/last name wraps onto its own row without a subject or delete button, and long subjects aren't truncated.
  - A booking notification shows the phone as `gfhdfghx@%$@%`, so the booking API stores phone numbers with letters and symbols (same root cause as BUG-WEB-03).
  - The incognito visit to `/admin/rooms` redirects to the login page, so admin is protected. But the **Logout button is shown on the login page before anyone has logged in** (seen 3 times).
  - After logout the browser goes to the front page, and admin pages/data aren't reachable with Back.
  - Admin booking on room 101 overlapping existing bookings is rejected (409), but the only message is **"Failed to create booking"**, with no reason given.
  - **Admin booking on room 102 for 1–6 Dec:** the modal kept showing "Failed to create booking" (left over from the previous attempt), yet the booking **"vkn nej, 01/12 – 06/12"** then appears on room 102. The owner is told it failed when it succeeded, and the check-in date is 4 days in the past. The request also sends `roomid` as a string (`"2"`).
  - **Room number validation is missing on the server:** a 39-digit room number and a room number made of letters both return **500 "An unexpected error occurred"** instead of a clear 400 validation message.
  - **Branding can't be saved, even unchanged:** Submit returns **400** because the site's own saved logo value (`/images/rbp-logo.jpg`) fails the URL check. Nothing is shown on screen, and the response exposes internal Java class and method names (`com.automationintesting.api.BrandingController.updateBranding … java.sql.SQLException`).
  - Opening and deleting messages updates the unread counter correctly.
  - On mobile the public home page lays out well. On the admin Rooms page the table collapses into a single column, with all the headers (Room #, Type, Price…) listed first and the values below, so you can't tell which value belongs to which column. Creating an empty room on mobile shows only "Failed to create room".
  - The shared data **reset at about 13:24** during the session (rooms 105/105/101 Double disappeared and my earlier bookings were gone), so the possible 5 Dec overlap from Session A could not be confirmed in the Report.
- **What surprised me:** that editing a room's price rewrites the price of a booking a guest has already made, and that a room with a live booking can be deleted without any warning.
- **Bugs and questions raised:** BUG-WEB-05 (room price change rewrites existing booking price), BUG-WEB-06 (room with a booking can be deleted, booking lost), BUG-WEB-07 (duplicate room numbers allowed), BUG-WEB-08 (branding can't be saved; error hidden from the user and leaks internals), BUG-WEB-09 (admin told booking failed when it was created), plus 500 errors on invalid room numbers and minor issues: Logout shown before login; message list layout breaks with long names. Questions: should deleting a room cancel its bookings and notify the guests? Should a booking keep the price at the time of booking?
- **Covered / consciously skipped:** covered room create/edit/delete, room validation, messages and admin access control. Pressed Submit on Branding only with the existing values, and changed nothing (any change would affect every other tester on the shared site). Did not edit other testers' bookings.

### Session C: Screen vs API (DevTools)
- **Charter:** Use Chrome DevTools (Network tab) to compare what the screen shows with what the API returns, and find logic that exists only in the browser.
- **Heuristic:** Consistency oracle (screen ↔ API response ↔ admin view) + "follow the data" from form to request payload to stored record.
- **Time box:** 05-Dec-2026, 13:57 – 14:13 IST (~16 min), Chrome 158 on Linux. At 13:57 the shared site had **zero rooms** (`GET /ui-api/room` → `{"rooms":[]}`), so I created two rooms in admin first. Other testers changed the same room during the session (room id 4 went from "101" £110 to "105" £99 at about 14:06).
- **What I tried:**
  - C1 home room cards vs `GET /ui-api/room`
  - C2 room page vs `GET /ui-api/room/4`
  - C3 calendar "Unavailable" blocks vs `GET /ui-api/report/room/4` after booking 18–20 Dec
  - C4 searched every response for the £25 / £15 fees
  - C5 invalid booking form vs the 400 error body and the request payload
  - C6 `GET /ui-api/branding` vs the Contact / Location / footer sections
  - C7 contact form → `POST /ui-api/message` → admin Messages
- **What I saw:**
  - **Fees exist only in the browser.** Cleaning £25 and Service £15 appear in no API response. A Network search finds them only as literal strings in the JS bundle (`children: "£25"`, `"£15"`). Together with Session A (the booking request sends no price), the server never receives or stores the total the guest agreed to.
  - **"Max 2 Guests" has no source.** `/ui-api/room/4` returns only accessible, description, features, image, roomName, roomPrice, roomid and type. The page shows "Max 2 Guests" for every room, both Single rooms and before and after the room changed, so it's hard-coded.
  - **roomName is never shown.** The API has "101"/"100", but cards and room pages show only the type ("Single", "Single Room"), so two Single rooms look identical to a guest.
  - The calendar matches the report API: bookings 5–6 and 18–20 Dec are returned with an exclusive end date, and the checkout day is shown as free, which is correct. But when the URL already holds dates that are booked, the calendar still shows them as "Selected" on top of the Unavailable block and lets the guest press Reserve. That leads to the 409 crash (BUG-WEB-02).
  - Validation errors on screen are **exactly** the API's error list (same 3 messages, 400 Bad Request). The UI just prints the raw server text, so there's no client-side check and no field names (BUG-WEB-04).
  - Branding: name, address, phone and email are the same in the JSON, the Contact section and the footer. The map coordinates (52.635, 1.273) point to real streets (Dereham Road, Nelson Street) unrelated to the fictional address.
  - Contact form: payload matches the form (the UI label "Message" is sent as `description`), the response is `{"success":true}`, the message appears in admin with the same data, and it is marked read after opening.
- **Questions / to re-check:**
  - A valid-looking email `test.calendar@example.com` was rejected with "must be a well-formed email address" (also seen in Session A with `test2@example.com`). It may be a leading/trailing space that isn't trimmed. To re-check by retyping carefully and inspecting the payload.
  - Once, the booking payload had check-in **2026-12-22** while the URL said 18–20 Dec and the summary showed 2 nights. I need to check whether the summary, calendar selection and payload can disagree.
  - The price summary said "£110 × 1 nights" (grammar, and only 1 night) just before a booking confirmed for 18–20 Dec (2 nights).
- **What surprised me:** that the fees shown to the guest are hard-coded in the front end and never reach the server.
- **Bugs raised:** BUG-WEB-13 (price shown to the guest is never sent or stored; fees hard-coded), BUG-WEB-14 ("Max 2 Guests" hard-coded / room number never shown). Confirms BUG-WEB-02 and BUG-WEB-04.
- **Covered / consciously skipped:** covered all 7 planned comparisons. Skipped repeating checks on rooms other testers kept changing, and didn't change branding.

---

## Part 3: Test cases
Full sheet: `test-cases/test-cases.xlsx` (same content in `test-cases.csv`). There are 35 cases, each with ID, area, title, preconditions, steps, test data, expected result, priority, type and layer. I also added the result I observed on 05-Dec-2026 and the matching evidence/bug ID, because most cases came straight out of my exploratory sessions.

| Layer | Count | Minimum |
|---|---|---|
| UI | 5 | 5 |
| UX | 5 | 5 |
| Functional | 12 | 12 |
| Negative / Edge | 7 | 7 |
| Integration | 3 | 3 |
| Non-functional | 3 | 3 |
| **Total** | **35** | 35 |

Results (05–06 Dec 2026): 14 Pass, 16 Fail, 3 Partial, 2 Not run (TC-29 and TC-30, not run because of time).

**The 8 I would automate first, and why:**
| Case | Why first |
|---|---|
| TC-11 Guest books an available room | Core revenue path; if it breaks, nothing else matters. Run on every build |
| TC-12 Same room can't be double-booked | Top business risk; a cheap API-level check gives a clear pass/fail |
| TC-16 Admin login valid/invalid | Gate for every admin test; fast and stable |
| TC-20 Room price edit doesn't change existing bookings | Money rule that fails silently; a regression nobody would notice by eye |
| TC-23 Checkout before check-in rejected, never a negative price | Boundary rule that needs both UI and API checks; easy to data-drive |
| TC-24 Phone accepts digits only | Data-driven validation; many inputs in one test |
| TC-31 API rejects what the UI blocks | UI-only validation can be bypassed; protects data quality |
| TC-32 Contact message reaches admin | The owner's only enquiry channel; breaks silently |

I picked these because they are high risk, repeatable, deterministic (each creates its own data), and fast at the API level. UX wording, layout and accessibility judgement stay manual.

Three of them are already written as Playwright tests in `automation/` (bonus): TC-11/TC-12 (book a room, then the same nights are refused with 409), TC-32 (contact message reaches admin), and TC-31 (API must reject past dates). TC-31 is marked as a known failure until BUG-API-02 is fixed. Last run 06-Dec-2026: 3 passed, with TC-31 as an expected failure.

---

## Part 4: API testing (Restful-booker)

Collection: `api/collection.json` (tokens removed). Environment: `api/environment.json` (secrets blank).

### 4.1 Coverage
34 requests in 4 folders, 82 assertions. Every request checks the status code and response time (< 3000 ms), and most also check Content-Type and the body. Last full run: newman, 06-Dec-2026 00:00 IST, 34/34 requests executed, **71 assertions passed and 11 failed**. All 11 failures are real findings (below), not broken tests. Average response time was 305 ms (max 1272 ms, for the full list of booking ids).

| Category | Requests | Which |
|---|---|---|
| Chained flow | 7 | 01–07: auth → create → get → put → patch → delete → get 404 |
| Authentication / permission | 10 | A1–A10 (A3 creates its own booking, A9 checks it wasn't changed, A10 cleans up) |
| Positive | 5 | N1 ping, N2 list, N3 filter by name, N4 filter by dates, W1 valid website booking |
| Negative | 10 | N5 unknown id, N6 missing firstname, N7 totalprice "abc", N8 checkout before checkin, N9 price 0, N10 price −100, W2 past dates, W3 phone with letters, W4 room 999999, W5 guest sets depositpaid |
| Edge | 2 | N11 300-character first name, N12 Accept: application/xml |
| **Total** | **34** | |

### 4.2 Chained flow and assertions
1. `POST /auth` → saves `{{token}}`. Asserts: 200, `token` is a non-empty string, `Content-Type` is JSON, response time < 3000 ms
2. `POST /booking` → saves `{{bookingId}}`. Asserts: 200, body echoes every field sent, `bookingid` is a number
3. `GET /booking/{{bookingId}}`. Asserts: 200, data equals what was created
4. `PUT /booking/{{bookingId}}` (Cookie token). Asserts: 200, every field replaced
5. `PATCH /booking/{{bookingId}}` (Basic auth). Asserts: 200, only the patched fields changed, others unchanged
6. `DELETE /booking/{{bookingId}}`. Asserts 2xx and logs the exact code. It returns **201 Created** with body `Created` (see D4)
7. `GET /booking/{{bookingId}}`. Asserts: 404, booking is gone

Test data is unique per run (first name `QA` + timestamp, dates 60–63 days ahead, set in a pre-request script), so the flow survives data resets and other people using the same public API. Result: all 7 steps and their 26 assertions passed, both in the Postman Runner and in newman (`evidence/API-RUN-01-summary-82-tests-chained-flow-pass.png`, `API-run-output.txt`).

### 4.3 Authentication
| Scenario | Request | Expected | Actual |
|---|---|---|---|
| `POST /auth` valid credentials | 01 | 200 + token | ✅ 200, `{"token":"<token>"}` |
| `POST /auth` wrong password | A1 | an error status (401) | ❌ **200**, body `{"reason":"Bad credentials"}` |
| `POST /auth` empty body | A2 | 400 / 401 | ❌ **200**, body `{"reason":"Bad credentials"}` |
| PUT with `Cookie: token=<valid>` | 04 | 200 | ✅ 200, all fields replaced |
| PATCH with `Authorization: Basic` (admin) | 05 | 200 | ✅ 200, only patched fields changed |
| PUT with no credentials | A4 | 403 | ✅ 403 Forbidden |
| PUT with invalid token | A5 | 403 | ✅ 403 Forbidden |
| Token sent as `Authorization: Bearer <token>` | A6 | not documented | 403. The token only works as a cookie |
| PATCH with wrong Basic password | A7 | 403 | ✅ 403 Forbidden |
| DELETE with no credentials | A8 | 403 | ✅ 403 Forbidden |
| Booking unchanged after the refused calls | A9 | 200, same name | ✅ unchanged |
| DELETE a booking that was already deleted (valid token) | 06 sent twice | 404 | ❌ **403 Forbidden** (`evidence/API-FLOW-06-delete-again-403-forbidden.png`) |

**Summary:** Changes are accepted in two ways: the token from `/auth` sent as a `Cookie: token=...` header, or HTTP Basic auth with the admin user. A token sent as a Bearer header is refused. Missing, invalid or wrong credentials on PUT/PATCH/DELETE are refused with 403, and the booking stays unchanged. That is the important part, and it works. Two things are wrong with status codes. First, `/auth` returns 200 even when the login fails, so a client has to read the body to know it failed. Second, 401 (not logged in) is never used: everything is 403, including deleting a booking that doesn't exist, where 404 would be right. A 403 there tells the caller "you're not allowed" when the real problem is "it isn't there".

### 4.4 Differences between API behaviour and its documentation
Compared against https://restful-booker.herokuapp.com/apidoc/index.html.

| # | Endpoint | Docs say | API actually does | Evidence |
|---|---|---|---|---|
| D1 | `POST /booking` with `"totalprice":"abc"` (N7) | `totalprice` is a **Number** | Accepted with 200 and a new booking id. The price is silently stored as `null`: `"totalprice":null` | `API-run-output.txt` (N7), `API-RUN-05-...png` |
| D2 | `POST /booking` without `firstname` (N6) | `firstname` is a required field | **500 Internal Server Error** instead of a 400 that names the missing field | `API-run-output.txt` (N6), `API-RUN-05-...png` |
| D3 | `POST /auth` with a wrong password or an empty body (A1, A2) | Only the success response is documented (200 + token) | **200 OK** with `{"reason":"Bad credentials"}`. A failed login looks like a success at HTTP level | `API-run-output.txt` (A1, A2), `API-RUN-04-...png` |
| D4 | `DELETE /booking/{id}` (06), `GET /ping` (N1) | Docs list `201 Created` for both | It matches the docs (201, body `Created`), but 201 means "a resource was created". A normal REST client expects 200/204 for delete and 200 for a health check, so a generic client may treat this wrongly. I note it as a design issue, not a mismatch | `API-run-output.txt` (06, N1) |
| D5 | `DELETE /booking/{id}` for an id that no longer exists | Not documented | **403 Forbidden** with a valid token, where 404 is expected | `API-FLOW-06-delete-again-403-forbidden.png` |

Also checked, and these match the docs: `GET /booking/{unknown}` returns 404 (N5). The date filter (N4) and name filter (N3) return a JSON array of ids. A 300-character first name is stored in full (N11). N12 (Accept: application/xml) is not counted. In my first run the request also carried a JSON Accept header, so the 418 response isn't reliable. I fixed the request and will report it only after re-running it.

### 4.5 Website vs its own API
1. Made a booking in the browser with DevTools open and copied the `POST /ui-api/booking` request (Copy as cURL, Session C, `evidence/EXP-C-*`).
2. Rebuilt it in Postman (folder 04, uses `{{webUrl}}`) and changed one thing at a time. Each request uses its own dates in 2026/2027, so they don't collide with each other.

| Variation | Website UI allows it? | API response | Problem? |
|---|---|---|---|
| W1 valid booking (as the UI sends it) | Yes | 201 Created | No. Baseline |
| W2 past dates (checkin 2026-11-01) | **No**: past days can't be clicked in the calendar (Session A) | **201 Created**, booking id returned | **Yes**: the rule exists only in the browser |
| W3 phone with letters | Yes (BUG-WEB-03) | **201 Created** | Yes: no validation on either side |
| W4 room id 999999 (doesn't exist) | No: can only book a listed room | **201 Created** with `"roomid":999999` | **Yes**: orphan booking (same as SQL audit A3) |
| W5 `"depositpaid": true` sent by the guest | Not a field in the UI: the browser always sends `false` | **201 Created**, stored `"depositpaid":true` | **Yes**: a guest can mark their own deposit as paid |
| Checkout before checkin | UI shows a negative total (£-260) and Reserve stays active (BUG-WEB-01) | 409 Conflict, then the page crashes (Session A, EXP-A-14) | The booking is refused, but with 409 ("conflict") rather than 400 ("invalid dates"), and the UI never stops it early |
| Same dates as an existing booking | UI lets you submit | 409 Conflict, then the page crashes (BUG-WEB-02) | The API does check this; the UI handles it badly |

**Conclusion:** the website's booking API trusts the client for past dates, room id and deposit status. Anyone who can copy a request from DevTools can create bookings the screen would never allow. These rules must be checked on the server (BUG-API-02).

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

### 5.3 From data to API
| Data problem | Request sent to Restful-booker | Response | Conclusion |
|---|---|---|---|
| A1 checkout before checkin | N8: `POST /booking` with `"checkin":"2026-03-05","checkout":"2026-03-03"` | **200 OK**, booking created (id 1796 in the Postman Runner, 5104 in newman), dates stored exactly as sent | The API lets this data in. Booking 3 in the dataset could have come straight from the API |
| A8/A11 zero or negative price | N9 `"totalprice":0`, N10 `"totalprice":-100` | **200 OK** for both. Stored `0` and `-100` | No price validation. Free or negative-price bookings are possible |
| (related) price of the wrong type | N7 `"totalprice":"abc"` | **200 OK**, stored `null` | Explains how a booking can end up with no price at all |

Evidence: `evidence/API-N8-checkout-before-checkin-accepted-200.png`, `API-RUN-05-n6-n7-n8-create-validation-fail.png`, `API-RUN-06-n9-n10-price-fail-w1-pass.png`, `API-run-output.txt`.

### 5.4 Most serious data problem
See **BUG-DATA-01** in Part 6.

---

## Part 6: Bug reports

**Severity** is the impact on the user or business (Critical / High / Medium / Low). **Priority** is how soon it should be fixed (P1–P4).
**Kind:** Functional bug · UX · Accessibility · Documentation mismatch · Data problem.
Required mix: ≥2 API, ≥1 data, ≥2 non-obvious (state, admin ↔ public, UI ↔ API). At least 8 in total.

### Common environment (web bugs)
Website https://automationintesting.online (shared public instance, not run locally) · Google Chrome 158 on Ubuntu Linux, laptop, DevTools open · 05-Dec-2026, times in IST as listed per bug · the site resets its data regularly, so each bug lists the data it needs.

### Summary
| ID | Title | Kind | Source | Severity | Priority |
|---|---|---|---|---|---|
| BUG-WEB-05 | Editing a room's price silently changes the price of existing guest bookings | Functional bug (non-obvious: admin ↔ booking data) | Part 2, Session B | High | P1 |
| BUG-WEB-06 | Room with a confirmed booking can be deleted without warning; the booking disappears | Functional bug (non-obvious: state change) | Session B | High | P1 |
| BUG-DATA-01 | Same room confirmed for two guests on overlapping nights, and one booking charged twice | Data problem | Part 5 | Critical | P1 |
| BUG-WEB-02 | Whole page crashes ("This page couldn't load") when the booking API returns 409 | Functional bug / UX (UI ↔ API) | Session A | High | P2 |
| BUG-WEB-01 | Checkout before check-in shows a negative total (£-260) and Reserve stays active | Functional bug | Session A | Medium | P2 |
| BUG-WEB-08 | Branding can't be saved even unchanged; error hidden from the user and leaks server internals | Functional bug + security basics | Session B | Medium | P2 |
| BUG-WEB-09 | Admin is told "Failed to create booking" but the booking is created | Functional bug (non-obvious: state) | Session B | Medium | P2 |
| BUG-WEB-13 | Price shown to the guest is never sent to or stored by the server; fees hard-coded in the browser | Functional bug (non-obvious: UI ↔ API) | Session A + C | Medium | P2 |
| BUG-WEB-14 | "Max 2 Guests" is hard-coded and the room number is never shown to guests | UI ↔ API mismatch | Session C | Low | P3 |
| BUG-WEB-03 | Phone number made of letters or symbols is accepted for a booking | Functional bug (validation) | Session A + B | Medium | P3 |
| BUG-WEB-07 | Duplicate room numbers can be created | Functional bug / data | Session B (matches SQL A7) | Medium | P3 |
| BUG-WEB-04 | Booking validation messages don't say which field is wrong | UX problem | Session A | Medium | P3 |
| BUG-WEB-12 | Invalid room number returns 500 "An unexpected error occurred" | Functional bug | Session B | Low | P3 |
| BUG-WEB-11 | Broken room images all have alt text "Single Room", even on Double/Twin cards | Accessibility gap | Session A | Low | P3 |
| BUG-WEB-10 | Logout button shown on the admin login page before logging in | UI bug | Session A + B | Low | P4 |
| BUG-DATA-02 | Bookings stored with checkout before or equal to check-in, and still priced | Data problem | Part 5 | High | P2 |
| BUG-API-01 | `POST /booking` accepts impossible bookings: checkout before checkin, zero/negative price, text price stored as null | Functional bug + documentation mismatch | Part 4 / 5.3 | High | P2 |
| BUG-API-02 | Website booking API accepts past dates, a non-existent room and a guest-set `depositpaid: true` | Functional bug (non-obvious: UI ↔ API) | Part 4.5 | High | P1 |
| BUG-API-03 | Failed login returns 200; missing field returns 500; deleting a missing booking returns 403 | Documentation mismatch / wrong status codes | Part 4.3–4.4 | Medium | P3 |

---

### BUG-WEB-05: Editing a room's price silently changes the price of existing guest bookings
- **Kind:** Functional bug, non-obvious (admin change ↔ existing booking data)
- **Environment:** common · 05-Dec-2026 13:26–13:27 IST
- **Preconditions:** a room with at least one booking. Here, room 999 (created by me at £100) was booked by another tester's guest "sarath hello" for 5–6 Dec.
- **Steps to reproduce:**
  1. Admin → Rooms → open room 999. The bookings table shows sarath hello, **Price 100**.
  2. Click **Edit** and change Room price from 100 to **50**.
  3. Watch the bookings table, then click **Update**.
- **Actual:** the booking's price changes to **50** while typing and stays **50** after Update. Prices in other room pages (e.g. James Dean 4 nights = 400, Test Agent 3 nights = 300) also appear to be calculated from the current room price rather than stored.
- **Expected:** a booking keeps the price agreed when the guest booked. **Source:** the guest was shown and accepted a total at booking time; normal booking and accounting practice; my question to the PO in Part 1 ("Are room prices fixed or can they change?").
- **Severity:** High. Any price edit rewrites revenue history and booking totals: undercharging when lowered, and overcharging (or disputes) when raised.
- **Priority:** P1. Owners change prices routinely, so this will happen in normal use, and nothing tells them it happened.
- **Evidence:** `evidence/EXP-B-11-room-999-has-guest-booking-price-100.png`, `EXP-B-14-room-price-50-booking-price-follows.png`, `EXP-B-15-after-update-booking-price-50.png`

### BUG-WEB-06: Room with a confirmed booking can be deleted without warning; the booking disappears
- **Kind:** Functional bug, non-obvious (state change / admin ↔ guest data)
- **Environment:** common · 05-Dec-2026 13:27–13:28 IST
- **Preconditions:** room 999 with a confirmed booking for 5–6 Dec (guest "sarath hello").
- **Steps to reproduce:**
  1. Admin → Rooms → click **×** on room 999.
  2. Open `/admin/room/<id of 999>` (or use Back).
  3. Reload the page.
- **Actual:** the room is deleted immediately, with no confirmation and no warning about the booking. The room page then shows empty details ("Room: undefined preview image") with the booking at **price 0**. After a reload the booking is gone.
- **Expected:** deletion is blocked while future bookings exist, or the owner confirms a dialog that lists the affected bookings, which are then cancelled and the guests notified. **Source:** basic data integrity (no orphan bookings, matching SQL audit A3) and guest expectations.
- **Severity:** High. A guest with a confirmed booking can turn up to a room that no longer exists in the system.
- **Priority:** P1. One click, no undo, no warning.
- **Evidence:** `evidence/EXP-B-21-rooms-list-before-delete.png`, `EXP-B-22-deleted-room-page-booking-price-0.png`, `EXP-B-23-deleted-room-booking-gone-after-reload.png`

### BUG-WEB-02: Whole page crashes when the booking API returns 409
- **Kind:** Functional bug / UX (UI doesn't handle an API response)
- **Environment:** common · 05-Dec-2026 13:11 and 13:16 IST
- **Steps to reproduce:**
  1. Book room 1 for 5–6 Dec with valid data (confirmed).
  2. Open `https://automationintesting.online/reservation/1?checkin=2026-12-05&checkout=2026-12-06` again.
  3. Fill a valid form and click **Reserve Now**.
- **Actual:** `POST /ui-api/booking` returns **409**, and the whole page is replaced by Chrome's "This page couldn't load – Reload / Back". The same happens with checkout before check-in in the URL (BUG-WEB-01).
- **Expected:** the guest stays on the page and sees "Sorry, these dates are no longer available", with the calendar refreshed. **Source:** the site already shows inline errors for 400 responses; common UX practice for recoverable errors.
- **Severity:** High. The guest loses everything they typed and gets no explanation, a likely lost booking.
- **Priority:** P2. Happens whenever two guests want the same dates; fixing the error handling is small.
- **Evidence:** `evidence/EXP-A-24-same-dates-again-409-page-crash.png`, `EXP-A-14-negative-dates-409-page-crash.png`

### BUG-WEB-01: Checkout before check-in shows a negative total and Reserve stays active
- **Kind:** Functional bug
- **Environment:** common · 05-Dec-2026 13:10–13:11 IST
- **Steps to reproduce:**
  1. Open `https://automationintesting.online/reservation/1?checkin=2027-03-15&checkout=2027-03-12`
  2. Look at the Price Summary.
  3. Fill a valid form and click Reserve Now.
- **Actual:** Price Summary shows **"£100 x -3 nights = £-300, Cleaning £25, Service £15, Total £-260"**. Reserve Now is enabled. Submitting returns 409 and the page crashes.
- **Expected:** check-in after checkout is rejected before the form is shown (or the dates are swapped/reset), and a negative number of nights or price is never shown. **Source:** a stay can't have negative nights; my assumption 3 in Part 1.
- **Severity:** Medium. The server didn't save the booking, but the page shows a nonsensical price and leads into a crash.
- **Priority:** P2. Shared links and bookmarks carry dates in the URL, so real guests can land here.
- **Evidence:** `evidence/EXP-A-12-checkout-before-checkin-negative-price.png`, `EXP-A-13-negative-dates-phone-error.png`, `EXP-A-14-negative-dates-409-page-crash.png`

### BUG-WEB-08: Branding can't be saved even unchanged; error hidden and leaks server internals
- **Kind:** Functional bug + security basics (information disclosure)
- **Environment:** common · 05-Dec-2026 13:44 IST
- **Steps to reproduce:**
  1. Admin → **Branding**.
  2. Change nothing and click **Submit**.
  3. Look at the screen, then at `PUT /ui-api/branding` in DevTools.
- **Actual:** the response is **400**, because the site's own stored logo value `/images/rbp-logo.jpg` fails the "Url should be a correct url format" check. **Nothing is shown on screen.** The response body contains internal details: `org.springframework.http.ResponseEntity … com.automationintesting.api.BrandingController.updateBranding(…) throws java.sql.SQLException`.
- **Expected:** saving the current values succeeds (the stored default should pass the site's own validation). Any error is shown next to the Logo field, and the API returns only a short field message without class or method names. **Source:** consistency between stored data and validation rules; OWASP guidance on error handling (don't expose implementation details).
- **Severity:** Medium. The owner can't update the hotel's contact details or description without guessing that the logo field is the problem, and the response reveals the framework and code structure.
- **Priority:** P2.
- **Evidence:** `evidence/EXP-B-51-branding-submit-unchanged-400-no-ui-message.png`, `EXP-B-52-branding-400-response.png`, `EXP-B-requests.txt` #5
- **Note:** I submitted only the existing values, so nothing changed on the shared site.

### BUG-WEB-09: Admin is told "Failed to create booking" but the booking is created
- **Kind:** Functional bug, non-obvious (stale UI state)
- **Environment:** common · 05-Dec-2026 13:38–13:41 IST
- **Steps to reproduce:**
  1. Admin → Report. Drag across 1–6 Dec, enter a booking for room **101**, and click Book. 101 already has bookings, so you get 409 "Failed to create booking". Leave the modal open with the error showing.
  2. Drag 1–6 Dec again and enter **vkn / nej**, room **102**. Click Book.
  3. Open Admin → Rooms → room 102.
- **Actual:** the modal keeps showing **"Failed to create booking"**, but room 102 now lists **vkn nej, 01/12/2026 – 06/12/2026**. The check-in is 4 days in the past.
- **Expected:** the old error is cleared, and success is reported (or the modal closes). Past check-in dates are rejected or at least warned. **Source:** UI feedback should match the server result; the public site blocks past dates (TC-14).
- **Severity:** Medium. The owner believes it failed and may book again, which risks a duplicate or a 409 confusion.
- **Priority:** P2.
- **Evidence:** `evidence/EXP-B-32-admin-booking-overlap-409-failed.png`, `EXP-B-36-room102-stale-failed-message-second-request-ok.png`, `EXP-B-39-room102-booking-vkn-created-dec1-6.png`, `EXP-B-requests.txt` #1–#2
- **Note:** seen once; it needs a second run to confirm the exact trigger.

### BUG-WEB-13: Price shown to the guest is never sent to or stored by the server; fees hard-coded in the browser
- **Kind:** Functional bug, non-obvious (website ↔ its own API)
- **Environment:** common · 05-Dec-2026 13:04 and 14:07–14:08 IST
- **Steps to reproduce:**
  1. Open a room page with dates, e.g. `/reservation/<id>?checkin=2026-12-18&checkout=2026-12-20`. The Price Summary shows £99 × 2 nights + Cleaning £25 + Service £15 = **£238**.
  2. DevTools → Network → Ctrl+F `25` / `Cleaning`.
  3. Submit a valid booking and open the `POST /ui-api/booking` payload.
- **Actual:** the fees appear only as literal strings in the JS bundle (`children: "£25"`, `"£15"`), with no API field. The booking payload contains roomid, names, email, phone, depositpaid and dates, but **no price or total**. The confirmation shows no total, and admin shows a price computed from the *current* room price (see BUG-WEB-05).
- **Expected:** the server calculates or confirms the total (nightly price, fees) when the booking is created, stores it on the booking, and returns it so the confirmation and admin show the same amount the guest saw. **Source:** the guest agrees to £238 on screen; the restful-booker API itself has a `totalprice` field; Part 5 shows what goes wrong when totals don't match (audit A11/A13).
- **Severity:** Medium. Fees can change in a front-end release without the back-end knowing, and the amount in admin can differ from what the guest was shown.
- **Priority:** P2. It also causes BUG-WEB-05, so fixing it fixes both.
- **Evidence:** `evidence/EXP-C-24-c4-fees-on-screen-not-in-json.png`, `EXP-C-25-c4-network-search-fees-only-in-js.png`, `EXP-C-26-c4-js-bundle-hardcoded-25-15.png`, `EXP-A-requests.txt` #4

### BUG-WEB-14: "Max 2 Guests" is hard-coded and the room number is never shown to guests
- **Kind:** UI ↔ API mismatch
- **Environment:** common · 05-Dec-2026 14:02–14:06 IST
- **Steps:** open any room page with DevTools open and compare the page with `GET /ui-api/room/<id>`.
- **Actual:** the page shows "Max 2 Guests" for every room, including Single rooms and the same room before and after it was changed, but the API has no capacity field. The API's `roomName` ("101", "100") is never displayed, so two Single rooms look identical on the home page.
- **Expected:** capacity comes from room data (or isn't shown), and the room number or name is visible so guests and staff refer to the same room. **Source:** the room JSON is the system of record; the admin identifies rooms by number.
- **Severity:** Low (misleading info; a guest booking a Single for 2 people might be refused at check-in). **Priority:** P3.
- **Evidence:** `evidence/EXP-C-12-c2-room-page-vs-room-json-no-guest-field.png`, `EXP-C-13-c2-max-2-guests-not-in-json.png`, `EXP-C-09-c1-home-cards-vs-room-json.png`

### BUG-WEB-03: Phone number made of letters or symbols is accepted for a booking
- **Kind:** Functional bug (server-side validation missing)
- **Environment:** common · 05-Dec-2026 13:15 IST
- **Steps to reproduce:**
  1. Open room 1 for 5–6 Dec.
  2. Fill First name `abcc`, Last name `aska`, a valid email, Phone **`abcdefghijk`**.
  3. Reserve Now.
- **Actual:** **201 Created**, "Booking Confirmed". The admin message for another booking shows the phone **`gfhdfghx@%$@%`**, so symbols are stored too.
- **Expected:** a phone number contains only digits (optionally a leading +, spaces), and letters are rejected. **Source:** the field is labelled Phone and has a length rule (11–21), so it is meant to be a number; the owner needs it to call the guest.
- **Severity:** Medium. The owner can't contact the guest.
- **Priority:** P3.
- **Evidence:** `evidence/EXP-A-22-phone-letters-valid-email.png`, `EXP-A-23-phone-letters-booking-confirmed.png`, `EXP-B-19-message-phone-special-chars.png`, `EXP-A-requests.txt` #6

### BUG-WEB-07: Duplicate room numbers can be created
- **Kind:** Functional bug / data integrity
- **Environment:** common · 05-Dec-2026 13:23 and 13:26 IST
- **Steps to reproduce:** Admin → Rooms → create room **999** → create another room **999**.
- **Actual:** both are created. Before a reset, the list also had two rooms numbered **105**.
- **Expected:** the room number is unique, and the second is rejected with "Room 999 already exists". **Source:** the room number is how staff and guests identify a room; same issue as SQL audit A7 (two rooms '101').
- **Severity:** Medium. Bookings and the calendar ("Room: 999") become ambiguous.
- **Priority:** P3.
- **Evidence:** `evidence/EXP-B-10-duplicate-room-number-999-accepted.png`, `EXP-B-03-rooms-list-duplicate-105-before-reset.png`

### BUG-WEB-04: Booking validation messages don't say which field is wrong
- **Kind:** UX problem
- **Environment:** common · 05-Dec-2026 13:03–13:13 IST
- **Steps to reproduce:** open any room → Reserve Now → submit the guest form empty (or with a 10-digit phone).
- **Actual:** the box lists messages such as "must not be empty", "size must be between 11 and 21", "size must be between 3 and 18", "Firstname should not be blank". No field name, duplicated meanings, not next to the fields.
- **Expected:** each message names its field ("Phone must be 11–21 digits") and appears under that field, which is highlighted. **Source:** WCAG 2.1 SC 3.3.1 Error Identification and 3.3.3 Error Suggestion; the contact form on the same site does say which rule failed.
- **Severity:** Medium. Guests can't tell what to fix, which adds friction at the money step.
- **Priority:** P3.
- **Evidence:** `evidence/EXP-A-06-empty-form-validation-errors.png`, `EXP-A-09-phone-10-digits-rejected.png`, `EXP-A-17-firstname-2-chars-rejected.png`

### BUG-WEB-12: Invalid room number returns a 500 server error
- **Kind:** Functional bug
- **Environment:** common · 05-Dec-2026 13:42–13:43 IST
- **Steps to reproduce:** Admin → Rooms → create a room with number `ABCHHJE` (and separately a 39-digit number), price 11 → Create.
- **Actual:** **500** `{"errors":["An unexpected error occurred"]}`, and the screen shows "An unexpected error occurred".
- **Expected:** **400** with a clear rule, e.g. "Room number must be 1–5 digits". **Source:** HTTP semantics (RFC 9110: 4xx for client errors, 5xx only for server faults); price validation on the same form already returns 400.
- **Severity:** Low. The data isn't saved, but the owner isn't told what to fix, and a 500 shows an unhandled path.
- **Priority:** P3.
- **Evidence:** `evidence/EXP-B-41-room-number-long-500-unexpected-error.png`, `EXP-B-42-room-500-response.png`, `EXP-B-43-room-number-letters-500.png`, `EXP-B-requests.txt` #3–#4

### BUG-WEB-11: Broken room images all have alt text "Single Room"
- **Kind:** Accessibility gap
- **Environment:** common · 05-Dec-2026 13:20 IST
- **Steps:** home → Check Availability 05/12–06/12 → look at the Double and Twin cards (images fail to load).
- **Actual:** both broken images show alt text **"Single Room"**.
- **Expected:** alt text describes the actual room ("Double room"). **Source:** WCAG 2.1 SC 1.1.1 Non-text Content.
- **Severity:** Low. Screen-reader users hear the wrong room type. **Priority:** P3.
- **Evidence:** `evidence/EXP-A-26-availability-today-alt-text-single-room.png`, `EXP-A-08-home-suite-card-broken-image-placeholder-text.png`

### BUG-WEB-10: Logout button shown on the admin login page before logging in
- **Kind:** UI bug (state)
- **Environment:** common · 05-Dec-2026 12:45, 13:23, 13:29 (incognito) IST
- **Steps:** open `/admin` while logged out (incognito works).
- **Actual:** the header shows a red **Logout** button above the Login form.
- **Expected:** Logout only appears when a session exists. **Source:** consistency; it misleads users about their login state.
- **Severity:** Low. **Priority:** P4.
- **Evidence:** `evidence/EXP-B-01-logout-shown-on-failed-login.png`, `EXP-B-02-logout-button-on-login-page.png`, `EXP-B-27-incognito-admin-rooms-redirects-to-login.png`

### BUG-DATA-01: Same room confirmed for two guests on overlapping nights; one of them charged twice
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

### BUG-DATA-02: Bookings stored with checkout before or equal to checkin, and still priced
- **Kind:** Data problem · **Source:** Part 5 (A1, A2, A11)
- **Environment:** as above
- **Steps:** Run A1 and A2.
- **Actual:** Booking 3: checkin 2026-03-05, checkout 2026-03-03 (−2 nights), totalprice 8,000. Booking 4: checkin = checkout = 2026-03-20 (0 nights), totalprice 3,800.
- **Expected:** checkout strictly after checkin, and total = nights × price. Source: the meaning of a stay, and the pricing rule implied by `price_per_night`.
- **Severity:** High. Guests are charged for impossible stays, and occupancy and revenue reports are wrong. **Priority:** P2. Data is corrupt, but the guest can be refunded manually.
- **Evidence:** `evidence/SQL-output.txt` (queries A1, A2, A11). The same data gets through the API: Restful-booker accepted checkout before checkin with 200 (N8, see 5.3 and BUG-API-01).

### BUG-API-01: `POST /booking` accepts impossible bookings (checkout before checkin, zero/negative price, text price)
- **Kind:** Functional bug + documentation mismatch (`totalprice` is documented as a Number)
- **Environment:** https://restful-booker.herokuapp.com · Postman Runner 05-Dec-2026 23:48 IST and newman 5.3.2 06-Dec-2026 00:00 IST · Ubuntu Linux
- **Steps to reproduce:**
  1. `POST /booking` with header `Content-Type: application/json` and body `{"firstname":"DateTest","lastname":"Tester","totalprice":150,"depositpaid":true,"bookingdates":{"checkin":"2026-03-05","checkout":"2026-03-03"},"additionalneeds":"Breakfast"}`
  2. Repeat with valid dates and `"totalprice":0`, then `-100`, then `"abc"`.
- **Actual:** Every request returns **200 OK** with a new `bookingid`. Checkout 2026-03-03 is stored before checkin 2026-03-05. Prices `0` and `-100` are stored as sent. `"abc"` is stored as `"totalprice":null`.
- **Expected:** 400 Bad Request that names the invalid field, and nothing saved. **Source of expectation:** the API docs (`totalprice` Number; checkin/checkout are booking dates), and the basic rule that a stay ends after it starts. The B&B website's own UI shows a negative total for this case (BUG-WEB-01), and the SQL audit found the same corrupt rows (BUG-DATA-02).
- **Severity:** High. Corrupt bookings break occupancy and revenue, and a null or negative price can mean free or refunded stays. **Priority:** P2. Server-side validation is cheap to add.
- **Evidence:** `evidence/API-N8-checkout-before-checkin-accepted-200.png`, `API-RUN-05-n6-n7-n8-create-validation-fail.png`, `API-RUN-06-n9-n10-price-fail-w1-pass.png`, `API-run-output.txt` (N7–N10)
  ```
  'checkout<checkin ->', 200, '{"bookingid":5104,"booking":{"firstname":"DateTest",...,
   "bookingdates":{"checkin":"2026-03-05","checkout":"2026-03-03"}}}'
  'totalprice=abc ->', 200, '{"bookingid":5097,...,"totalprice":null,...}'
  ```

### BUG-API-02: Website booking API accepts past dates, a non-existent room, and a guest-set `depositpaid: true`
- **Kind:** Functional bug, non-obvious (rule enforced only in the browser; UI ↔ API)
- **Environment:** https://automationintesting.online `/ui-api/booking`, no login (same as a guest) · newman 06-Dec-2026 00:00 IST
- **Steps to reproduce:**
  1. On the home page, open a room, choose dates, fill the form and Reserve with DevTools open. Copy the `POST /ui-api/booking` request as cURL.
  2. Replay it, changing one field at a time: `checkin/checkout` to `2026-11-01/2026-11-03` (past), `roomid` to `999999`, `depositpaid` to `true`.
- **Actual:** All three return **201 Created**. Past booking id 9 was created. Booking 11 has `"roomid":999999`, a room that doesn't exist. Booking 12 is stored with `"depositpaid":true`.
- **Expected:** 400 for past dates and an unknown room, and `depositpaid` set only by the payment/admin side (ignored or rejected from a guest). **Source:** the UI itself: past days are disabled in the calendar, only listed rooms can be booked, and the form has no deposit field and always sends `false`.
- **Severity:** High. Anyone with DevTools can create bookings the business never allowed: bookings in the past, orphan bookings (SQL A3), or "deposit paid" with no payment (SQL A16). **Priority:** P1. The fix is server-side and protects the money flow.
- **Evidence:** `evidence/API-RUN-07-website-w2-w4-fail.png`, `API-RUN-08-website-w2-w5-fail.png`, `API-run-output.txt` (W2, W4, W5)
  ```
  'Past dates ->', 201, '{"bookingdates":{"checkin":"2026-11-01","checkout":"2026-11-03"},"bookingid":9,...}'
  'Room 999999 ->', 201, '{...,"bookingid":11,...,"roomid":999999}'
  'depositpaid=true from public form ->', 201, '{...,"bookingid":12,"depositpaid":true,...}'
  ```

### BUG-API-03: Wrong HTTP status codes: failed login is 200, missing field is 500, deleting a missing booking is 403
- **Kind:** Documentation mismatch / wrong status codes
- **Environment:** https://restful-booker.herokuapp.com · 05–06 Dec 2026
- **Steps:** (a) `POST /auth` with `{"username":"admin","password":"wrong"}`, and again with `{}`. (b) `POST /booking` without `firstname`. (c) Create a booking, delete it with a valid token (201), then send the same DELETE again.
- **Actual:** (a) 200 OK with `{"reason":"Bad credentials"}`. (b) 500 Internal Server Error. (c) 403 Forbidden.
- **Expected:** (a) 401 Unauthorized. (b) 400 Bad Request naming the field. (c) 404 Not Found. **Source:** HTTP status code meaning (RFC 9110), and the API's own docs, which list `firstname` as required and only document success for `/auth`.
- **Severity:** Medium. Clients and monitoring that rely on status codes treat a failed login as success, count user errors as server outages (500), and show "not allowed" for a booking that is simply gone. **Priority:** P3.
- **Evidence:** `evidence/API-RUN-04-auth-wrong-password-and-empty-body-fail.png`, `API-RUN-05-...png`, `API-FLOW-06-delete-again-403-forbidden.png`, `API-run-output.txt` (A1, A2, N6)

---

## Part 7: Test strategy and improvements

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

| # | Problem (seen in my testing) | Change | Effort | Value |
|---|---|---|---|---|
| 1 | Bookings take their price from the *current* room price, so editing a room rewrites past bookings (BUG-WEB-05); rooms with bookings can be deleted (BUG-WEB-06) | Store the agreed nightly price and total on each booking at creation time; block deleting rooms with future bookings (FK + soft delete) | Medium | Very high: protects revenue and guests |
| 2 | Validation lives mostly in the browser: letters accepted in phone (BUG-WEB-03), negative-night prices (BUG-WEB-01), 500 on bad room numbers (BUG-WEB-12) | One server-side validation layer for every API, plus DB constraints (UNIQUE room number, CHECK checkout > checkin, CHECK price ≥ 1), mirroring the SQL constraints in Part 5 | Medium | High: stops bad data at the source |
| 3 | Error handling is inconsistent: 409 crashes the page (BUG-WEB-02), branding errors are hidden and leak internals (BUG-WEB-08), generic "Failed to create booking" | A shared error handler: every 4xx shows a field-level message; the API returns short, safe messages; no stack or class names | Low | High: fewer lost bookings, safer |
| 4 | No automated safety net; resets and shared data make manual checks slow | Run the 8 "automate first" cases (Part 3) as API + Playwright tests in CI on every PR, each creating its own data | Low–Medium | High |
| 5 | Accessibility and UX gaps (field errors not named, wrong alt text, admin table on mobile) | Add axe-core checks to CI; label errors per field (WCAG 3.3.1); responsive card layout for admin tables | Low | Medium (and expected on government projects) |

---

## Appendix: AI usage
AI (Claude) was used to set up the repository, draft templates, and draft the SQL queries and test strategy. I ran every query, request and test myself, compared outputs against my own expectations, and edited the text to match what I observed. All findings and evidence come from my own testing.
