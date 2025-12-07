// react/src/utils/pushNotification.js

const PUBLIC_VAPID_KEY = import.meta.env.VITE_VAPID_PUBLIC_KEY;

function urlBase64ToUint8Array(base64String) {
  if (!base64String) {
    throw new Error('VITE_VAPID_PUBLIC_KEY is missing in .env file');
  }
  const padding = '='.repeat((4 - base64String.length % 4) % 4);
  const base64 = (base64String + padding)
    .replace(/-/g, '+')
    .replace(/_/g, '/');

  const rawData = window.atob(base64);
  const outputArray = new Uint8Array(rawData.length);

  for (let i = 0; i < rawData.length; ++i) {
    outputArray[i] = rawData.charCodeAt(i);
  }
  return outputArray;
}

export async function subscribeUserToPush(userId) {
  if (!('serviceWorker' in navigator)) return;
  
  if (!userId) {
      console.error("Cannot subscribe: Missing User ID");
      return;
  }
  const permission = await Notification.requestPermission();
  if (permission !== 'granted') {
      console.warn("Izin notifikasi ditolak oleh user.");
      return; // Berhenti di sini, jangan lanjut error
  }

  try {
    const register = await navigator.serviceWorker.register('/sw.js');
    await navigator.serviceWorker.ready;

    const subscription = await register.pushManager.subscribe({
      userVisibleOnly: true,
      applicationServerKey: urlBase64ToUint8Array(import.meta.env.VITE_VAPID_PUBLIC_KEY)
    });

    // Kirim userId bersama data subscription
    await fetch('/api/node/notifications/subscribe', {
      method: 'POST',
      body: JSON.stringify({
        subscription: subscription,
        userId: userId
      }),
      headers: {
        'content-type': 'application/json'
      }
    });
    
    console.log(`✅ User ${userId} subscribed to push notifications!`);

  } catch (error) {
    if (error.name === 'NotAllowedError') {
        console.error("Gagal subscribe: User memblokir notifikasi di browser.");
    } else {
        console.error('Failed to subscribe to push:', error);
    }
  }
}