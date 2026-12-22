// Seed academic calendar entries and department room bookings.
// Venue IDs match the Flutter app's venue IDs (venue-1 .. venue-4).

const academicCalendar = [
  {
    id: 'cal-1',
    title: 'Fall Semester Classes Begin',
    type: 'semester',
    startDateTime: '2026-09-28T08:00:00Z',
    endDateTime: '2026-09-28T17:00:00Z',
    description: 'First day of lectures for undergraduate programmes.',
  },
  {
    id: 'cal-2',
    title: 'Midterm Examination Week',
    type: 'exam',
    startDateTime: '2026-11-16T08:00:00Z',
    endDateTime: '2026-11-20T18:00:00Z',
    description: 'Shared halls prioritized for scheduled midterm exams.',
  },
  {
    id: 'cal-3',
    title: 'Club & Activities Fair Week',
    type: 'campus',
    startDateTime: '2026-12-01T09:00:00Z',
    endDateTime: '2026-12-05T17:00:00Z',
    description: 'Student clubs may book approved campus venues.',
  },
  {
    id: 'cal-4',
    title: 'Final Examination Period',
    type: 'exam',
    startDateTime: '2027-01-11T08:00:00Z',
    endDateTime: '2027-01-22T18:00:00Z',
    description: 'No student club events permitted in exam halls.',
  },
];

// Intentional conflict: event-1 and event-2 are both at venue-2 (Tech Lab)
// with overlapping times (09:00–12:00 and 10:30–13:00 on 2026-12-05).
const bookings = [
  {
    id: 'event-1',
    title: 'Flutter and Dart Workshop',
    description:
      'A hands-on workshop covering Flutter fundamentals and building your first cross-platform app.',
    category: 'tech',
    startDateTime: '2026-12-05T09:00:00Z',
    endDateTime: '2026-12-05T12:00:00Z',
    agenda: '09:00 Intro to Dart\n10:00 Widget basics\n11:00 Build a mini-app',
    speakerName: 'Meron Tadesse',
    speakerBio:
      'Senior Flutter developer at a local fintech company with 5 years of experience.',
    imageUrl: 'https://picsum.photos/seed/flutter/800/400',
    participantLimit: 60,
    organizerId: 'user-organizer-1',
    clubId: 'club-1',
    venueId: 'venue-2',
  },
  {
    id: 'event-2',
    title: 'AI and Machine Learning Seminar',
    description:
      'Industry experts discuss the latest trends in AI and how to break into the field as a student.',
    category: 'tech',
    startDateTime: '2026-12-05T10:30:00Z',
    endDateTime: '2026-12-05T13:00:00Z',
    agenda: '10:30 Keynote\n11:30 Panel Q&A\n12:30 Networking',
    speakerName: 'Dr. Kibrom Haile',
    speakerBio: 'AI researcher at AAU with a PhD from MIT.',
    imageUrl: 'https://picsum.photos/seed/aiml/800/400',
    participantLimit: 60,
    organizerId: 'user-organizer-1',
    clubId: 'club-1',
    venueId: 'venue-2',
  },
  {
    id: 'event-3',
    title: 'Open Source Hackathon',
    description:
      'A 6-hour hackathon where teams build solutions to real campus problems.',
    category: 'tech',
    startDateTime: '2026-12-10T08:00:00Z',
    endDateTime: '2026-12-10T14:00:00Z',
    agenda: '08:00 Team formation\n09:00 Hacking\n13:00 Demo pitches',
    speakerName: 'Liya Girma',
    speakerBio: 'Full-stack engineer and open-source contributor.',
    imageUrl: 'https://picsum.photos/seed/hackathon/800/400',
    participantLimit: 100,
    organizerId: 'user-organizer-1',
    clubId: 'club-1',
    venueId: 'venue-3',
  },
  {
    id: 'event-4',
    title: 'Career Fair 2026',
    description:
      'Meet recruiters from 30+ companies. Bring your CV. All programmes welcome.',
    category: 'career',
    startDateTime: '2026-12-12T09:00:00Z',
    endDateTime: '2026-12-12T17:00:00Z',
    agenda: '09:00 Doors open\n12:00 CV clinic\n16:00 Speed interviews',
    speakerName: 'Hana Worku',
    speakerBio: 'Head of Talent Acquisition at EthioTech.',
    imageUrl: 'https://picsum.photos/seed/careerfair/800/400',
    participantLimit: 500,
    organizerId: 'user-organizer-1',
    clubId: 'club-2',
    venueId: 'venue-1',
  },
  {
    id: 'event-6',
    title: 'Campus Cultural Night',
    description:
      'An evening of food, music, and dance celebrating diverse campus cultures.',
    category: 'social',
    startDateTime: '2026-12-20T18:00:00Z',
    endDateTime: '2026-12-20T22:00:00Z',
    agenda: '18:00 Food stalls open\n19:00 Performances\n21:00 Open dance',
    speakerName: 'Tsion Bekele',
    speakerBio: 'Campus life coordinator and cultural ambassador.',
    imageUrl: 'https://picsum.photos/seed/cultural/800/400',
    participantLimit: 1000,
    organizerId: 'user-organizer-1',
    clubId: 'club-5',
    venueId: 'venue-4',
  },
  {
    id: 'event-8',
    title: 'Photography Exhibition',
    description:
      'Student photographers showcase their best work from the semester.',
    category: 'arts',
    startDateTime: '2026-12-18T10:00:00Z',
    endDateTime: '2026-12-18T16:00:00Z',
    agenda: '10:00 Gallery opens\n13:00 Artist talks\n15:30 Award ceremony',
    speakerName: 'Fikirte Hailu',
    speakerBio: 'Lecturer in Visual Arts and Photography.',
    imageUrl: 'https://picsum.photos/seed/photo/800/400',
    participantLimit: 100,
    organizerId: 'user-organizer-1',
    clubId: 'club-3',
    venueId: 'venue-3',
  },
  {
    id: 'event-10',
    title: 'Inter-Faculty Football Tournament',
    description:
      'The annual inter-faculty 5-a-side football championship. 8 faculties compete.',
    category: 'sports',
    startDateTime: '2026-12-07T08:00:00Z',
    endDateTime: '2026-12-07T18:00:00Z',
    agenda: '08:00 Group stage\n13:00 Semi-finals\n16:00 Final and trophy',
    speakerName: 'Coach Dawit Tefera',
    speakerBio: 'Head of campus sports and certified UEFA coach.',
    imageUrl: 'https://picsum.photos/seed/football/800/400',
    participantLimit: 500,
    organizerId: 'user-organizer-1',
    clubId: 'club-4',
    venueId: 'venue-4',
  },
];

function findVenueConflicts(list) {
  const conflicts = [];

  for (let i = 0; i < list.length; i++) {
    for (let j = i + 1; j < list.length; j++) {
      const first = list[i];
      const second = list[j];

      if (first.venueId !== second.venueId) {
        continue;
      }

      const firstStart = new Date(first.startDateTime);
      const firstEnd = new Date(first.endDateTime);
      const secondStart = new Date(second.startDateTime);
      const secondEnd = new Date(second.endDateTime);

      if (firstStart < secondEnd && secondStart < firstEnd) {
        conflicts.push({
          venueId: first.venueId,
          firstEvent: first,
          secondEvent: second,
        });
      }
    }
  }

  return conflicts;
}

module.exports = {
  academicCalendar,
  bookings,
  findVenueConflicts,
};
