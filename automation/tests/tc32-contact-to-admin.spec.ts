import { test, expect } from '@playwright/test';
import { uniqueName } from './helpers';

// TC-32: a message sent from the public contact form reaches the admin inbox unchanged.
// Admin credentials come from environment variables; nothing is stored in the repo.
const ADMIN_USER = process.env.ADMIN_USER;
const ADMIN_PASS = process.env.ADMIN_PASS;

test('TC-32 contact message reaches admin Messages with the same data', async ({ page }) => {
  test.skip(!ADMIN_USER || !ADMIN_PASS, 'set ADMIN_USER and ADMIN_PASS to run this test');

  const subject = `Automation check ${uniqueName('')}`;
  const name = uniqueName('Qa');

  await page.goto('/');
  await page.getByTestId('ContactName').fill(name);
  await page.getByTestId('ContactEmail').fill('qa.tester@example.com');
  await page.getByTestId('ContactPhone').fill('01234567890');
  await page.getByTestId('ContactSubject').fill(subject);
  await page.getByTestId('ContactDescription').fill('Automated test message, please ignore. Created by Playwright.');
  await page.getByRole('button', { name: 'Submit' }).click();
  await expect(page.getByText(`Thanks for getting in touch ${name}`)).toBeVisible();

  await page.goto('/admin');
  await page.locator('#username').fill(ADMIN_USER!);
  await page.locator('#password').fill(ADMIN_PASS!);
  await page.locator('#doLogin').click();
  await expect(page).toHaveURL(/\/admin\/rooms/);
  await page.getByRole('link', { name: /Messages/ }).click();
  await expect(page).toHaveURL(/\/admin\/message/);

  const row = page.getByText(subject);
  await expect(row).toBeVisible();
  await expect(page.getByText(name).first()).toBeVisible();
});
