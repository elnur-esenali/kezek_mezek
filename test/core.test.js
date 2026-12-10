import test from 'node:test';
import assert from 'node:assert/strict';
import { createHmac } from 'node:crypto';
import { verifyTelegramInitData } from '../src/auth.js';
import { parseLighthouseAssignment } from '../src/lighthouse.js';
import { canonicalSubjectName, datesForRule, starterRules, weekStartFor } from '../src/schedule.js';

test('Telegram identity is accepted only with a fresh valid signature', async () => {
  const token = 'test-token';
  const now = 1791100000;
  const entries = [['auth_date', String(now)], ['signature', 'telegram-ed25519-signature'], ['user', JSON.stringify({ id: 123, first_name: 'Aruzhan' })]];
  const check = entries.map(([key, value]) => `${key}=${value}`).join('\n');
  const secret = createHmac('sha256', 'WebAppData').update(token).digest();
  const hash = createHmac('sha256', secret).update(check).digest('hex');
  const raw = new URLSearchParams([...entries, ['hash', hash]]).toString();
  assert.equal((await verifyTelegramInitData(raw, token, now)).id, 123);
  assert.equal(await verifyTelegramInitData(raw.replace('Aruzhan', 'Elnur'), token, now), null);
  assert.equal(await verifyTelegramInitData(raw, token, now + 86401), null);
});

test('Lighthouse notices provide assignment identity without a submission date', () => {
  const parsed = parseLighthouseAssignment(`📋 New Assignment Posted!\n\n📚 Subject: Design and Analysis of Algorithms\n📝 Assignment: Assignment 2 is due\n👨‍🏫 Instructor: Rakhymbayeva Zhaniya\n📅 Due Date: 2026-10-07 23:59`);
  assert.deepEqual(parsed, {
    subject: 'Design and Analysis of Algorithms', title: 'Assignment 2',
    instructor: 'Rakhymbayeva Zhaniya'
  });
  assert.equal(parseLighthouseAssignment('Feedback for Assignment 2'), null);
});

test('new trimester practicals use photographed days, times and rooms', () => {
  assert.equal(starterRules.length, 12);
  const web = starterRules.filter(([name]) => name === 'WEB Technologies 2 (Back End)');
  assert.deepEqual(web, [
    ['WEB Technologies 2 (Back End)', 1, '12:00', '13:55', 'C1.1.222'],
    ['WEB Technologies 2 (Back End)', 4, '12:00', '12:50', 'C1.1.239K (1C)']
  ]);
  assert.ok(!web.some(([, day]) => day === 5), 'Friday Web class is a lecture');
  assert.ok(starterRules.some(([name, day, start, end, room]) =>
    name === 'Blockchain Technologies 1' && day === 6 && start === '18:00' && end === '19:50' && room === 'C1.1.227P'));
  assert.equal(weekStartFor('2026-12-10'), '2026-12-07');
  assert.deepEqual(datesForRule({ weekday: 1 }, '2026-12-07', 7), ['2026-12-07']);
  assert.deepEqual(datesForRule({ weekday: 4 }, '2026-12-07', 7), ['2026-12-10']);
  assert.equal(canonicalSubjectName('Computer organization and architecture'), 'Computer Organisation and Architecture');
});
