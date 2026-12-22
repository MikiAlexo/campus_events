const express = require('express');
const { academicCalendar, bookings, findVenueConflicts } = require('./data');

const app = express();
const PORT = process.env.PORT || 3000;

// Allow Flutter web / local dev clients to access the API.
app.use((req, res, next) => {
  res.setHeader('Access-Control-Allow-Origin', '*');
  res.setHeader('Access-Control-Allow-Methods', 'GET, OPTIONS');
  res.setHeader('Access-Control-Allow-Headers', 'Content-Type');
  if (req.method === 'OPTIONS') {
    return res.sendStatus(204);
  }
  return next();
});

app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', service: 'campus-events-schedule-api' });
});

app.get('/api/calendar', (req, res) => {
  res.json(academicCalendar);
});

app.get('/api/bookings', (req, res) => {
  const { venueId } = req.query;
  const filtered = venueId
    ? bookings.filter((item) => item.venueId === venueId)
    : bookings;

  const sorted = [...filtered].sort(
    (a, b) => new Date(a.startDateTime) - new Date(b.startDateTime),
  );

  res.json(sorted);
});

app.get('/api/bookings/conflicts', (req, res) => {
  res.json(findVenueConflicts(bookings));
});

app.use((req, res) => {
  res.status(404).json({ error: `Route not found: ${req.path}` });
});

app.listen(PORT, () => {
  console.log(`Campus Events schedule API running at http://localhost:${PORT}`);
});
