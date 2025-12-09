// Di dalam file sw.js (React & PHP)

self.addEventListener('push', function(event) {
  if (event.data) {
    const data = event.data.json();
    
    const options = {
      body: data.message,
      icon: '/uploads/ui/placeholder.png', 
      badge: '/uploads/ui/placeholder.png',
      data: {
        // Gunakan URL dari payload, kalau tidak ada pakai root
        url: data.url || '/' 
      },
      vibrate: [100, 50, 100],
      actions: [
        {
          action: 'open-url',
          // Ubah teks tombol jadi lebih umum
          title: 'Lihat Detail' 
        }
      ]
    };

    event.waitUntil(
      self.registration.showNotification(data.title || 'Nimonspedia', options)
    );
  }
});

// Event click juga perlu dipastikan menangani URL absolute (http://...)
self.addEventListener('notificationclick', function(event) {
  event.notification.close();
  
  // Ambil url dari data notifikasi
  const targetUrl = event.notification.data.url;

  event.waitUntil(
    self.clients.matchAll({ type: 'window' }).then(windowClients => {
      // Cek apakah tab dengan URL tersebut sudah terbuka
      for (let client of windowClients) {
        // Kita pakai includes agar fleksibel
        if (client.url.includes(targetUrl) && 'focus' in client) {
          return client.focus();
        }
      }
      // Jika belum, buka tab baru dengan URL lengkap
      if (self.clients.openWindow) {
        return self.clients.openWindow(targetUrl);
      }
    })
  );
});

