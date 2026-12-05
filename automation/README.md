# Automation (bonus)

Three Playwright tests for the cases I marked "automate first" in `test-cases/test-cases.csv`.
They run against the shared public site, https://automationintesting.online.

| Test file | Test case | What it checks |
|---|---|---|
| `tests/tc11-tc12-booking.spec.ts` | TC-11 + TC-12 | A guest books room 1 through the UI. The booking request returns 201 and "Booking Confirmed" is shown. Sending the same nights again returns 409. |
| `tests/tc32-contact-to-admin.spec.ts` | TC-32 | A message sent from the contact form appears in Admin → Messages with the same name and subject. |
| `tests/tc31-ui-api-parity.spec.ts` | TC-31 / BUG-API-02 | The booking API should reject past dates, because the UI does. **Known bug:** the API returns 201. The test is marked `test.fail()`, so it shows as an expected failure (✘) and the run stays green. When the bug is fixed, Playwright reports "expected to fail, but passed", and that's the reminder to remove the marker. |

## How the tests stay reliable on a shared, resetting site
- Every test creates its own data: random first names, and random dates 200–600 days ahead (or in the past, for TC-31). They don't depend on existing bookings, and they don't clash with other users or earlier runs.
- TC-31 expects exactly **400**. A 409 means the dates collided with another booking, not that validation worked, so it isn't counted as a pass.
- Waits use Playwright's auto-waiting and URL checks, never fixed sleeps.
- `workers: 1` and no retries keep the number of requests low.

## Run
Needs Node 18+ and Google Chrome installed (the tests use the installed Chrome, so no browser download is needed).

```bash
cd automation
npm install
# admin credentials are passed in at run time and never stored in the repo
ADMIN_USER=<admin user> ADMIN_PASS=<admin password> npx playwright test
```
PowerShell:
```powershell
cd automation
npm install
$env:ADMIN_USER="<admin user>"; $env:ADMIN_PASS="<admin password>"; npx playwright test
```
Without the variables, TC-32 is skipped and the other two still run. The HTML report is built with `npx playwright show-report`.

## Last run
06-Dec-2026, Chrome, Playwright 1.65: 3 passed (TC-31 as an expected failure, API returned 201 for past dates).
