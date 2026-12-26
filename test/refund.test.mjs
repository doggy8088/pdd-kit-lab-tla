import assert from 'node:assert/strict';
import { test } from 'node:test';
import { openPayment, refund, refundedOf } from '../src/refund.mjs';

// 金流公司需要一點時間才會回應，另一個請求會在這段時間插進來。
const gateway = () => new Promise(resolve => setTimeout(resolve, 10));

test('顧客連按兩次退款，只會退一次', async () => {
  const db = openPayment(100);
  const answers = await Promise.all([refund(db, 100, gateway), refund(db, 100, gateway)]);
  assert.equal(refundedOf(db), 100, `實際退了 ${refundedOf(db)} 元`);
  assert.deepEqual(answers, [true, false]);
});

test('可以分次退款，直到餘額用完', async () => {
  const db = openPayment(100);
  assert.equal(await refund(db, 30, gateway), true);
  assert.equal(await refund(db, 100, gateway), false);
  assert.equal(await refund(db, 70, gateway), true);
  assert.equal(refundedOf(db), 100);
});
