// Di dalam file sw.js (React & PHP)

self.addEventListener('push', function(event) {
  if (event.data) {
    const data = event.data.json();
    const targetUrl = data.url || '/';

    console.log('[SW] Push diterima:', data);

    // LOGIKA PENGECEKAN STATUS TAB
    const checkVisibilityAndShow = self.clients.matchAll({ 
      type: 'window', 
      includeUncontrolled: true 
    }).then(windowClients => {
      
      // Cek apakah ada tab yang URL-nya cocok DAN sedang terlihat (visible)
      const isChatOpen = windowClients.some(client => {
        const isUrlMatch = client.url.includes(targetUrl);
        // 'visible' artinya tab tidak di-minimize dan tidak di background tab
        const isVisible = client.visibilityState === 'visible'; 
        
        console.log(`[SW] Cek Tab: ${client.url} | Match: ${isUrlMatch} | Visible: ${isVisible}`);
        return isUrlMatch && isVisible;
      });

      // JIKA SEDANG DIBUKA USER: Jangan tampilkan notifikasi
      if (isChatOpen) {
        console.log('[SW] User sedang chat. Notifikasi DIREDAM (Silent).');
        return; 
      }

      // JIKA TIDAK: Tampilkan notifikasi
      const options = {
        body: data.message,
        icon: '/uploads/ui/placeholder.png', 
        badge: '/uploads/ui/placeholder.png',
        data: {
          url: targetUrl
        },
        vibrate: [100, 50, 100],
        actions: [
          {
            action: 'open-chat',
            title: 'Balas'
          }
        ]
      };

      return self.registration.showNotification(data.title || 'Nimonspedia', options);
    });

    event.waitUntil(checkVisibilityAndShow);
  }
});

self.addEventListener('notificationclick', function(event) {
  event.notification.close();
  const urlToOpen = event.notification.data.url;

  event.waitUntil(
    self.clients.matchAll({ type: 'window', includeUncontrolled: true }).then(windowClients => {
      // 1. Cek apakah tab sudah terbuka (baik visible maupun hidden), kalau ada fokuskan
      for (let client of windowClients) {
        if (client.url.includes(urlToOpen) && 'focus' in client) {
          return client.focus();
        }
      }
      // 2. Kalau tidak ada, buka baru
      if (self.clients.openWindow) {
        return self.clients.openWindow(urlToOpen);
      }
    })
  );
});

