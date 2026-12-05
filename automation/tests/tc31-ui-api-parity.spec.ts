import { test, expect } from '@playwright/test';
import { uniqueName } from './helpers';

// TC-31: the booking API must refuse what the UI refuses.
// The UI greys out past days, so a booking for past dates should be rejected
// by the server too. Today it is accepted with 201 (BUG-API-02), so this test is
// marked as an expected failure. When the bug is fixed the test starts "passing
// unexpectedly" and Playwright reports it - that is the signal to remove test.fail().
// Random past nights (30-330 days ago) so we don't hit our own earlier bookings
// and get a 409 "conflict" instead of the validation answer we are testing.
function randomPastStay() {
  const start = new Date();
  start.setDate(start.getDate() - 30 - Math.floor(Math.random() * 300));
  const end = new Date(start);
  end.setDate(end.getDate() + 2);
  const fmt = (d: Date) => d.toISOString().slice(0, 10);
  return { checkin: fmt(start), checkout: fmt(end) };
}

test('TC-31 booking API rejects past dates like the UI does', async ({ request }) => {
  test.fail(true, 'Known bug BUG-API-02: /ui-api/booking accepts past dates (201)');

  const res = await request.post('/ui-api/booking', {
    data: {
      roomid: 1,
      firstname: uniqueName('Past'),
      lastname: 'Tester',
      email: 'qa.tester@example.com',
      phone: '01234567890',
      depositpaid: false,
      bookingdates: randomPastStay(),
    },
  });
  console.log('past dates ->', res.status(), await res.text());
  expect(res.status(), 'past dates should be a validation error').toBe(400);
});
