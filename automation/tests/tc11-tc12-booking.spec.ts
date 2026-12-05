import { test, expect } from '@playwright/test';
import { randomStay, uniqueName } from './helpers';

// TC-11: a guest can book an available room with valid data.
// TC-12: the same room cannot be booked again for the same nights.
test('TC-11/TC-12 guest books a room, and the same dates are then refused', async ({ page, request }) => {
  const { checkin, checkout } = randomStay(2);
  const guest = { firstname: uniqueName('Qa'), lastname: 'Tester', email: 'qa.tester@example.com', phone: '01234567890' };

  await page.goto(`/reservation/1?checkin=${checkin}&checkout=${checkout}`);
  await expect(page.getByText('2 nights')).toBeVisible();
  await page.locator('#doReservation').click();

  await page.getByPlaceholder('Firstname').fill(guest.firstname);
  await page.getByPlaceholder('Lastname').fill(guest.lastname);
  await page.getByPlaceholder('Email').fill(guest.email);
  await page.getByPlaceholder('Phone').fill(guest.phone);

  const [bookingResponse] = await Promise.all([
    page.waitForResponse(r => r.url().includes('/ui-api/booking') && r.request().method() === 'POST'),
    page.getByRole('button', { name: 'Reserve Now' }).click(),
  ]);
  expect(bookingResponse.status()).toBe(201);
  await expect(page.getByText(/booking confirmed/i)).toBeVisible();

  // TC-12: replay the same booking through the site's own API -> must be refused.
  const again = await request.post('/ui-api/booking', {
    data: { roomid: 1, ...guest, firstname: uniqueName('Qa'), depositpaid: false, bookingdates: { checkin, checkout } },
  });
  expect(again.status(), 'second booking for the same nights').toBe(409);
});
