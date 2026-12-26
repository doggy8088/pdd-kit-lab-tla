import { DatabaseSync } from 'node:sqlite';

/** 建立一筆已付款的訂單，已退金額從 0 開始。 */
export function openPayment(balance) {
  const db = new DatabaseSync(':memory:');
  db.exec('CREATE TABLE payment (balance INTEGER NOT NULL, refunded INTEGER NOT NULL)');
  db.prepare('INSERT INTO payment VALUES (?, 0)').run(balance);
  return db;
}

export const refundedOf = db => db.prepare('SELECT refunded FROM payment').get().refunded;

/** 退款：核准回傳 true，餘額不足回傳 false。gateway 代表呼叫金流公司。 */
export async function refund(db, amount, gateway) {
  // 對應模型的 Refund：檢查與扣款在同一個 UPDATE 完成。
  const { changes } = db
    .prepare('UPDATE payment SET refunded = refunded + ? WHERE balance - refunded >= ?')
    .run(amount, amount);
  // 對應模型的 Reject：沒有更新任何資料，就是餘額不足。
  if (changes === 0) return false;
  await gateway(amount);
  return true;
}
