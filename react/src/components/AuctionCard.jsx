import { useState, useEffect, useRef } from 'react';


function AuctionCard({ auction, onClick, onTimerEnd, serverOffset, user}) {
  const [timeLeft, setTimeLeft] = useState(null);
  // ref utk lacak apakah ontimerend suadh dipanggil utk state 'scheduled' ini
  const hasTriggeredRef = useRef(false);
  // reset ref jika status lelang berubah  
  useEffect(() => {
    hasTriggeredRef.current = false;
  }, [auction.status]);

  useEffect(() => {
    if (['ended', 'cancelled'].includes(auction.status)) {
        return;
    }
    const calculateTime = () => {
      const now = Date.now() + serverOffset;
      let targetTime;
      if (auction.status === 'active') {
        // cek apakah sudah ada bid? (bisa cek dari bidder_count atau last_bid_time)
        const hasBid = parseInt(auction.bidder_count) > 0;

        if (hasBid && auction.last_bid_time) {
            // case 1: Sudah ada bid -> Pakai Rule 15 Detik (Abaikan end_time asli)
            const lastBidTime = new Date(auction.last_bid_time).getTime();
            targetTime = lastBidTime + 15000;
        } else {
            // case 2: Belum ada bid -> Pakai Rule Jadwal Asli
            targetTime = new Date(auction.end_time).getTime();
        }
      } else {
        // Status Scheduled
        targetTime = new Date(auction.start_time).getTime();
      }
      const diff = targetTime - now;
      if (diff <= 0) {
        setTimeLeft(0);
        // hanya panggil ontimerend jika:
        // 1. status masih scheduled
        // 2. fungsi ontimerend ada
        // 3. belum pernah dipanggil sblmnua (cegah spam)
		if (auction.status === 'scheduled' && onTimerEnd && !hasTriggeredRef.current) {
            hasTriggeredRef.current = true;
            console.log(`⏳ Timer 0 detected for Auction ${auction.id}. Refreshing...`);
            onTimerEnd(); 
        }
        return;
      }
      setTimeLeft(diff > 0 ? diff : 0);
    };

    // Initial calculation
    calculateTime();
    // Update every second
    const interval = setInterval(calculateTime, 1000);
    return () => clearInterval(interval);
  }, [auction, serverOffset, onTimerEnd]);

  const formatTime = (ms) => {
    if (ms === null) return '--:--:--';
    if (ms <= 0) return '00:00:00'
    const totalSeconds = Math.floor(ms / 1000);
    const hours = Math.floor(totalSeconds / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;

    return `${hours.toString().padStart(2, '0')}:${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
  };

  // --- LOGIC BARU: Centralized Status UI Config (DRY) ---
  const getStatusUI = () => {
    const isWinner = user && String(user.id) === String(auction.winner_id);
    
    switch (auction.status) {
      case 'cancelled':
        return {
          label: 'DIBATALKAN',
          color: '#dc3545',
          border: '1px solid #dc3545',
          opacity: 0.7,
          message: '🚫 Dibatalkan Penjual'
        };
      case 'ended':
        return isWinner 
          ? { label: 'MENANG', color: '#28a745', border: '2px solid #28a745', opacity: 1, message: '🎉 ANDA MENANG!' }
          : { label: 'SELESAI', color: '#6c757d', border: '1px solid #ccc', opacity: 1, message: 'Lelang Ditutup' };
      case 'active':
        return {
          label: 'LIVE',
          color: '#007bff',
          border: '1px solid #ddd',
          opacity: 1,
          message: `Ends in: ${formatTime(timeLeft)}`
        };
      case 'scheduled': {
        const isQueue = (timeLeft === 0);
        return {
          label: 'AKAN DATANG',
          color: '#ffc107',
          border: '1px solid #ddd',
          opacity: 1,
          message: isQueue ? "⏳ Waiting Queue..." : `Starts in: ${formatTime(timeLeft)}`
        };
      }
      default:
        return { label: '', color: '#000', border: '1px solid #ddd', opacity: 1, message: '' };
    }
  };

  const ui = getStatusUI();

return (
    <div 
      onClick={onClick}
      style={{
        border: ui.border,         // Mengambil warna border dari config ui
        opacity: ui.opacity,       // Transparan jika cancelled
        borderRadius: '8px',
        padding: '15px',
        cursor: 'pointer',
        transition: 'all 0.3s',
        backgroundColor: '#fff',
      }}
      onMouseEnter={(e) => {
        // Efek shadow hanya jika tidak dibatalkan
        if(auction.status !== 'cancelled') e.currentTarget.style.boxShadow = '0 4px 8px rgba(0,0,0,0.2)';
      }}
      onMouseLeave={(e) => e.currentTarget.style.boxShadow = 'none'}
    >
      <div style={{ display: 'flex', justifyContent: 'flex-end', marginBottom: '10px' }}>
        <div style={{ 
            fontSize: '12px', fontWeight: 'bold', padding: '4px 8px', 
            borderRadius: '4px', color: 'white', 
            backgroundColor: ui.color 
        }}>
          {ui.label}
        </div>
      </div>
      
      {/* 2. GAMBAR (Hitam putih jika cancelled) */}
      <img 
        src={`/uploads/products/${auction.main_image_path ? auction.main_image_path.split('/').pop() : ''}`}
        alt={auction.product_name}
        style={{ 
            width: '100%', height: '150px', objectFit: 'cover', borderRadius: '4px',
            filter: auction.status === 'cancelled' ? 'grayscale(100%)' : 'none' 
        }}
        onError={(e) => { e.target.src = '/public/uploads/ui/placeholder.png'; }}
      />
      
      <h3 style={{ margin: '10px 0', fontSize: '16px', color: auction.status === 'cancelled' ? '#888' : '#000' }}>
        {auction.product_name}
      </h3>
      
      <p style={{ color: '#666', fontSize: '14px', margin: '5px 0' }}>
        {auction.store_name}
      </p>
      
      {/* 3. HARGA (Otomatis pilih Current Bid atau Starting Price) */}
      <p style={{ fontWeight: 'bold', color: ui.color, margin: '10px 0' }}>
        {['active', 'ended', 'cancelled'].includes(auction.status)
          ? `Price: Rp ${parseInt(auction.current_price).toLocaleString()}`
          : `Starting: Rp ${parseInt(auction.starting_price).toLocaleString()}`
        }
      </p>
      
      <p style={{ fontSize: '14px', color: '#666' }}>
        {auction.bidder_count} bidders
      </p>
      
      {/* 4. PESAN STATUS / TIMER (Diambil langsung dari ui.message) */}
      <div style={{ marginTop: '10px', paddingTop: '10px', borderTop: '1px solid #eee' }}>
         <p style={{ fontWeight: 'bold', color: ui.color, margin: 0 }}>
            {ui.message}
         </p>
      </div>
    </div>
  );
}
export default AuctionCard;