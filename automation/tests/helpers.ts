// Each test makes its own data: a random stay far in the future, so it does not
// clash with other people using the shared site or with our previous runs.
export function randomStay(nights = 2) {
  const start = new Date();
  start.setDate(start.getDate() + 200 + Math.floor(Math.random() * 400));
  const end = new Date(start);
  end.setDate(end.getDate() + nights);
  const fmt = (d: Date) => d.toISOString().slice(0, 10);
  return { checkin: fmt(start), checkout: fmt(end) };
}

export function uniqueName(prefix: string) {
  // letters only: the site rejects digits in names
  const letters = Math.random().toString(36).replace(/[^a-z]/g, '').slice(0, 6);
  return `${prefix}${letters}`;
}
