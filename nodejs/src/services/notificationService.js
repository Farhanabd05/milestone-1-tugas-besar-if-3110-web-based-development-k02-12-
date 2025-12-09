const webpush = require('web-push');
const pool = require('../config/database');

async function sendPushNotification(userId, title, message, url) {
  try {
    // 1. Ambil semua subscription user ini dari DB
    const result = await pool.query(`
      SELECT endpoint, p256dh_key, auth_key 
      FROM Push_Subscriptions 
      WHERE user_id = $1
    `, [userId]);

    const payload = JSON.stringify({ title, message, url });

    // 2. Kirim ke semua device user tersebut
    const promises = result.rows.map(sub => {
      const pushSubscription = {
        endpoint: sub.endpoint,
        keys: {
          p256dh: sub.p256dh_key,
          auth: sub.auth_key
        }
      };
      const options = {
        TTL: 86400 
      };
      return webpush.sendNotification(pushSubscription, payload, options)
        .catch(err => {
          if (err.statusCode === 410 || err.statusCode === 404) {
            // Subscription sudah expired/invalid, hapus dari DB
            console.log('Subscription expired, deleting...');
            pool.query('DELETE FROM Push_Subscriptions WHERE endpoint = $1', [sub.endpoint]);
          } else {
            console.error('Push error:', err);
          }
        });
    });

    await Promise.all(promises);
    console.log(`📨 Push notification sent to User ${userId}`);

  } catch (error) {
    console.error('Error sending push notification:', error);
  }
}

module.exports = { sendPushNotification };