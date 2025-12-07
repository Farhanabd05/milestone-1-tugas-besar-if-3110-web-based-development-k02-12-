import { BrowserRouter, Routes, Route, Link } from 'react-router-dom';
import { useState, useEffect } from 'react';
import AuctionList from './pages/AuctionList';
import AuctionDetail from './pages/AuctionDetail';
import CreateAuction from './pages/CreateAuction';
import Toast from './components/Toast';
import { useAuctionWebSocket } from './hooks/useAuctionWebSocket';
import Chat from './pages/Chat';
import { subscribeUserToPush } from './utils/pushNotification';

function App() {
  const [role, setRole] = useState(null);
  const [currentUserId, setCurrentUserId] = useState(null);
  const { socket } = useAuctionWebSocket();
  const [toast, setToast] = useState(null);
  
  useEffect(() => {
    // cek user ID ke PHP
    fetch('/api/get_user_id.php')
      .then(res => res.json())
      .then(data => {
        if (data.success && data.user_id) {
            setRole(data.role);
            // cek izin dulu sebelum maksa subscribe
            if (Notification.permission === 'granted') {
                // kalau sudah diizinkan sebelumnya, baru kita refresh subscriptionnya
                subscribeUserToPush(data.user_id);
            } else if (Notification.permission === 'default') {
                // kalau statusnya 'default' (belum pernah ditanya), 
                // jgn tanya sekarang. biarin user klik tombol nanti.
                console.log("Menunggu user mengaktifkan notifikasi secara manual.");
            } else {
                console.log("User telah memblokir notifikasi.");
            }
        }
      })
      .catch(err => console.error("Gagal cek user:", err));
  }, []);
  useEffect(() => {
    // Cek role saat aplikasi dimuat
    fetch('/api/get_user_id.php')
      .then(res => res.json())
      .then(data => {
        if (data.success) {
          setRole(data.role);
          setCurrentUserId(data.user_id)
        }
      })
      .catch(err => console.error(err));
  }, []);
  
  useEffect(() => {
    if (socket) {
        socket.on('notification', (data) => {
            console.log("🔔 Notification received:", data);
            setToast({ message: data.message, type: data.type });
            const audio = new Audio('/public/uploads/ui/notif.mp3');
            audio.play().catch(e => console.log('Audio play failed', e));
        });
    }
    return () => {
        if (socket) socket.off('notification');
    };
  }, [socket]);
  
  return (
    <BrowserRouter>
      <div style={{ 
        margin: 0, 
        padding: 0, 
        width: '100%', 
        minHeight: '100vh',
        display: 'flex',
        flexDirection: 'column',
        backgroundColor: '#ffffff'
      }}>
        {toast && (
          <Toast 
            message={toast.message} 
            type={toast.type} 
            onClose={() => setToast(null)} 
          />
        )}
        <nav style={{ 
            padding: '15px 20px', 
            background: '#fff', 
            borderBottom: '1px solid #ddd', 
            margin: 0,
            display: 'flex',
            alignItems: 'center',
            gap: '20px',
            boxShadow: '0 2px 4px rgba(0,0,0,0.05)',
            flexShrink: 0
        }}>
          <a 
            href="http://localhost:8082/discovery.php" 
            style={{ 
              textDecoration: 'none', 
              color: '#00AA5B', 
              fontWeight: 'bold', 
              fontSize: '1.2em',
              display: 'flex',
              alignItems: 'center',
              gap: '5px'
            }}
          >
            ← Home (PHP)
          </a>

          <div style={{ width: '1px', height: '20px', background: '#ccc' }}></div>

          <Link 
            to="/auctions" 
            style={{ 
              textDecoration: 'none', 
              color: '#333', 
              fontWeight: '500',
              display: 'flex',
              alignItems: 'center',
              gap: '5px',
              transition: 'color 0.2s'
            }}
            onMouseOver={(e) => e.target.style.color = '#00AA5B'}
            onMouseOut={(e) => e.target.style.color = '#333'}
          >
            🏛️ Daftar Lelang
          </Link>
          
          <Link 
            to="/chat" 
            style={{ 
              textDecoration: 'none', 
              color: '#333', 
              fontWeight: '500',
              display: 'flex',
              alignItems: 'center',
              gap: '5px',
              transition: 'color 0.2s'
            }}
            onMouseOver={(e) => e.target.style.color = '#00AA5B'}
            onMouseOut={(e) => e.target.style.color = '#333'}
          >
            💬 Chat
          </Link>

          {role === 'SELLER' && (
            <Link 
              to="/create-auction" 
              style={{ 
                textDecoration: 'none', 
                color: '#333', 
                fontWeight: '500',
                display: 'flex',
                alignItems: 'center',
                gap: '5px',
                transition: 'color 0.2s'
              }}
              onMouseOver={(e) => e.target.style.color = '#00AA5B'}
              onMouseOut={(e) => e.target.style.color = '#333'}
            >
              ➕ Buat Lelang
            </Link>
          )}
          <button onClick={() => subscribeUserToPush(currentUserId)}>
            Aktifkan Notifikasi
          </button>
        </nav>

        <div style={{ flex: 1, margin: 0, padding: 0, overflow: 'hidden' }}>
          <Routes>
            <Route path="/chat" element={<Chat />} />
            <Route path="/auctions" element={<AuctionList />} />
            <Route path="/auction/:id" element={<AuctionDetail />} />
            <Route path="/create-auction" element={
                role === 'SELLER' ? <CreateAuction /> : <div>Akses Ditolak: Khusus Seller</div>
            } />
          </Routes>
        </div>
      </div>
    </BrowserRouter>
  );
}

export default App;