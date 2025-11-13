import * as admin from 'firebase-admin';
import * as functions from 'firebase-functions';

admin.initializeApp();
const db = admin.firestore();

function addInterval(date: admin.firestore.Timestamp, frequency: string, interval: number): admin.firestore.Timestamp {
  const base = date.toDate();
  switch (frequency) {
    case 'daily':
      base.setDate(base.getDate() + interval);
      break;
    case 'weekly':
      base.setDate(base.getDate() + 7 * interval);
      break;
    case 'monthly':
      base.setMonth(base.getMonth() + interval);
      break;
    case 'yearly':
      base.setFullYear(base.getFullYear() + interval);
      break;
    default:
      base.setDate(base.getDate() + interval);
      break;
  }
  return admin.firestore.Timestamp.fromDate(base);
}

export const recurringScheduler = functions.pubsub.schedule('* * * * *').onRun(async () => {
  const now = admin.firestore.Timestamp.now();
  const rulesSnap = await db
    .collection('recurring_rules')
    .where('active', '==', true)
    .where('next_run_at', '<=', now)
    .get();

  for (const ruleDoc of rulesSnap.docs) {
    const rule = ruleDoc.data();
    const ruleId = ruleDoc.id;
    const entityType = rule.entity_type as string;
    const nextRunAt = addInterval(rule.next_run_at ?? now, rule.frequency ?? 'monthly', rule.interval ?? 1);

    if (entityType === 'transaction') {
      const template = await db
        .collection('transactions')
        .where('recurring_rule_id', '==', ruleId)
        .orderBy('created_at', 'desc')
        .limit(1)
        .get();
      if (!template.empty) {
        const data = template.docs[0].data();
        const newDoc = db.collection('transactions').doc();
        data.transaction_id = newDoc.id;
        data.created_at = admin.firestore.FieldValue.serverTimestamp();
        data.updated_at = admin.firestore.FieldValue.serverTimestamp();
        data.date = admin.firestore.Timestamp.now();
        await newDoc.set(data);
      }
    } else if (entityType === 'bill') {
      const template = await db
        .collection('bills')
        .where('recurring_rule_id', '==', ruleId)
        .orderBy('due_date', 'desc')
        .limit(1)
        .get();
      if (!template.empty) {
        const data = template.docs[0].data();
        const newDoc = db.collection('bills').doc();
        data.bill_id = newDoc.id;
        data.created_at = admin.firestore.FieldValue.serverTimestamp();
        data.updated_at = admin.firestore.FieldValue.serverTimestamp();
        data.due_date = admin.firestore.Timestamp.now();
        data.status = 'unpaid';
        await newDoc.set(data);
      }
    }

    await ruleDoc.ref.update({
      next_run_at: nextRunAt,
      updated_at: admin.firestore.FieldValue.serverTimestamp(),
    });
  }
});

export const budgetAlert = functions.pubsub.schedule('0 * * * *').onRun(async () => {
  const now = admin.firestore.Timestamp.now();
  const budgetsSnap = await db
    .collection('budgets')
    .where('alert_threshold', '!=', null)
    .get();

  for (const budgetDoc of budgetsSnap.docs) {
    const budget = budgetDoc.data();
    if (budget.start_date.toDate() > now.toDate() || budget.end_date.toDate() < now.toDate()) {
      continue;
    }
    const scopeField = budget.user_id ? 'user_id' : 'group_id';
    const scopeValue = budget.user_id ?? budget.group_id;
    const txSnap = await db
      .collection('transactions')
      .where(scopeField, '==', scopeValue)
      .where('type', '==', 'expense')
      .where('category_id', '==', budget.category_id)
      .where('date', '>=', budget.start_date)
      .where('date', '<=', budget.end_date)
      .get();
    let spent = 0;
    txSnap.forEach((doc) => {
      const amount = doc.data().amount ?? 0;
      spent += Number(amount);
    });
    const threshold = Number(budget.alert_threshold ?? 0);
    const amount = Number(budget.amount ?? 0);
    if (amount > 0 && spent >= amount * threshold) {
      const notification = {
        noti_id: db.collection('notifications').doc().id,
        user_id: scopeValue,
        type: 'budget_alert',
        message: `Budget ${budget.category_id} is ${(spent / amount * 100).toFixed(0)}% used`,
        read_status: false,
        sent_at: admin.firestore.FieldValue.serverTimestamp(),
      };
      await db.collection('notifications').doc(notification.noti_id).set(notification);
    }
  }
});

export const billReminder = functions.pubsub.schedule('0 8 * * *').onRun(async () => {
  const now = admin.firestore.Timestamp.now();
  const inThreeDays = admin.firestore.Timestamp.fromDate(
    new Date(now.toDate().getTime() + 3 * 24 * 60 * 60 * 1000),
  );
  const billsSnap = await db
    .collection('bills')
    .where('status', '==', 'unpaid')
    .where('due_date', '>=', now)
    .where('due_date', '<=', inThreeDays)
    .get();

  for (const bill of billsSnap.docs) {
    const data = bill.data();
    const targetUser = data.user_id ?? data.owner_user_id;
    if (!targetUser) {
      continue;
    }
    const notification = {
      noti_id: db.collection('notifications').doc().id,
      user_id: targetUser,
      type: 'bill_reminder',
      message: `Bill ${data.name} is due on ${data.due_date.toDate().toDateString()}`,
      read_status: false,
      sent_at: admin.firestore.FieldValue.serverTimestamp(),
    };
    await db.collection('notifications').doc(notification.noti_id).set(notification);
  }
});
