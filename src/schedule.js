export const TIME_ZONE = 'Asia/Qyzylorda';

export const starterSubjects = [
  { name: 'WEB Technologies 2 (Back End)', color: '#A670D7' },
  { name: 'Computer Organisation and Architecture', color: '#4F82D9' },
  { name: 'Computational Mathematics', color: '#6867DD' },
  { name: 'Advanced programming 1', color: '#D29650' },
  { name: 'Kazakh (Russian) Language 2 (C1)', color: '#D57891' },
  { name: 'Blockchain Technologies 1', color: '#54A89E' }
];

// JS weekday: Sunday 0, Monday 1, ... Saturday 6. Adjacent periods of one practical are one defense session.
export const starterRules = [
  ['WEB Technologies 2 (Back End)', 1, '12:00', '13:55', 'C1.1.222'],
  ['Computer Organisation and Architecture', 2, '13:05', '13:55', 'C1.3.327 Computer Service Lab'],
  ['Computational Mathematics', 2, '16:00', '16:50', 'C1.2.249L'],
  ['Advanced programming 1', 3, '11:00', '12:50', 'C1.1.232K'],
  ['Computational Mathematics', 3, '14:00', '15:50', 'C1.1.347P'],
  ['WEB Technologies 2 (Back End)', 4, '12:00', '12:50', 'C1.1.239K (1C)'],
  ['Computer Organisation and Architecture', 4, '14:00', '15:50', 'C1.3.328 lab'],
  ['Kazakh (Russian) Language 2 (C1)', 4, '16:00', '17:50', 'C1.1.256P'],
  ['Advanced programming 1', 5, '12:00', '12:50', 'C1.1.353K'],
  ['Blockchain Technologies 1', 5, '17:00', '17:50', 'C1.1.244K'],
  ['Kazakh (Russian) Language 2 (C1)', 6, '11:00', '13:55', 'Online'],
  ['Blockchain Technologies 1', 6, '18:00', '19:50', 'C1.1.227P']
];

const subjectAliases = new Map([
  ['web technologies 2', 'WEB Technologies 2 (Back End)'],
  ['computer organization and arch', 'Computer Organisation and Architecture'],
  ['computer organization and architecture', 'Computer Organisation and Architecture'],
  ['computer organisation and arch', 'Computer Organisation and Architecture'],
  ['computational math', 'Computational Mathematics'],
  ['kazakh (russian) language ii', 'Kazakh (Russian) Language 2 (C1)'],
  ['kazakh (russian) language 2', 'Kazakh (Russian) Language 2 (C1)']
]);

export function canonicalSubjectName(name) {
  return subjectAliases.get(String(name).trim().toLowerCase()) || String(name).trim();
}

export function localToday(now = new Date()) {
  const parts = new Intl.DateTimeFormat('en-US', {
    timeZone: TIME_ZONE, year: 'numeric', month: '2-digit', day: '2-digit'
  }).formatToParts(now);
  const pick = type => parts.find(part => part.type === type).value;
  return `${pick('year')}-${pick('month')}-${pick('day')}`;
}

export function weekStartFor(dateValue) {
  const date = new Date(`${String(dateValue).slice(0, 10)}T00:00:00Z`);
  if (Number.isNaN(date.getTime())) throw new Error('Invalid defense week date.');
  const daysSinceMonday = (date.getUTCDay() + 6) % 7;
  date.setUTCDate(date.getUTCDate() - daysSinceMonday);
  return date.toISOString().slice(0, 10);
}

export function datesForRule(rule, fromDate, days = 56) {
  const result = [];
  const date = new Date(`${fromDate}T00:00:00Z`);
  for (let offset = 0; offset < days; offset++) {
    if (date.getUTCDay() === Number(rule.weekday)) result.push(date.toISOString().slice(0, 10));
    date.setUTCDate(date.getUTCDate() + 1);
  }
  return result;
}
