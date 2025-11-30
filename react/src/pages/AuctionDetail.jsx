import { useState, useEffect, useRef, useCallback } from 'react';
import { useParams } from 'react-router-dom';
import { useAuctionWebSocket } from '../hooks/useAuctionWebSocket';
import BidHistory from '../components/BidHistory';

function AuctionDetail() {
  const { id } = useParams();
  const [auction, setAuction] = useState(null);
  const [bidAmount, setBidAmount] = useState('');
  const [message, setMessage] = useState('');
  const [userBalance, setUserBalance] = useState(null);
  const [currentUserId, setCurrentUserId] = useState(null); 
  // Countdown states
  const [timeLeft, setTimeLeft] = useState(null);
  const [serverOffset, setServerOffset] = useState(0);
  const [auctionEnded, setAuctionEnded] = useState(false);
  
  const { socket, authenticated } = useAuctionWebSocket();
  const timerRef = useRef(null);

  const fetchUserBalance = useCallback(async () => {
    try {
      const balanceRes = await fetch('/api/get_user_balance.php');
      const balanceData = await balanceRes.json();
      if (balanceData.success) {
        setUserBalance(balanceData.balance);
      }
    } catch (error) {
      console.error('Failed to fetch balance:', error);
    }
  }, []); 

  // 1. FETCH AUCTION DATA & SERVER TIME
  useEffect(() => {
    const fetchData = async () => {
      try {
        // Fetch auction
        const auctionRes = await fetch(`/api/node/auctions?status=active`);
        const auctionData = await auctionRes.json();
        const found = auctionData.data.find(a => a.id == id);
        
        if (found) {
          setAuction(found);
          setBidAmount(parseInt(found.current_price) + 5000);
        }

        // Fetch server time untuk sync
        const timeRes = await fetch('/api/node/server-time');
        const timeData = await timeRes.json();
        const offset = timeData.serverTime - Date.now();
        setServerOffset(offset);
        try {
          const profileRes = await fetch('/api/get_user_id.php');
          const profileData = await profileRes.json();
          
          // Debugging: Cek data profile di console
          console.log("Profile Data:", profileData);

          if (profileData && profileData.user_id) {
             setCurrentUserId(profileData.user_id);
          }
        } catch (err) {
          console.error("Gagal load profile:", err);
        }
        fetchUserBalance();

      } catch (error) {
        console.error('Failed to fetch data:', error);
      }
    };

    fetchData();
  }, [id, fetchUserBalance]);

  // Listen for balance updates via WebSocket
  useEffect(() => {
    if (!socket) return;

    socket.on('bid-success', (data) => {
      setMessage('Your bid was placed successfully!');
      // Update balance locally (optimistic)
      if (data.newBalance !== undefined) {
        setUserBalance(data.newBalance);
      }
    });

    return () => socket.off('bid-success');
  }, [socket]);

  // 2. COUNTDOWN TIMER LOGIC
  useEffect(() => {
    if (!auction || !auction.end_time) return;

    const endTime = new Date(auction.end_time).getTime();

    function updateCountdown() {
      const now = Date.now() + serverOffset;
      const remaining = endTime - now;

      if (remaining <= 0) {
        setTimeLeft(0);
        setAuctionEnded(true);
        setMessage('Auction has ended!');
        return; // Stop timer
      }

      setTimeLeft(remaining);
      
      // Schedule next update
      timerRef.current = setTimeout(updateCountdown, 1000);
    }

    // Start countdown
    updateCountdown();

    // Cleanup
    return () => {
      if (timerRef.current) {
        clearTimeout(timerRef.current);
      }
    };
  }, [auction, serverOffset]);

  // 3. HANDLE PAGE VISIBILITY (sleep/background)
  useEffect(() => {
    const handleVisibilityChange = () => {
      if (!document.hidden && auction) {
        // Tab visible again - recalculate
        const now = Date.now() + serverOffset;
        const endTime = new Date(auction.end_time).getTime();
        const remaining = endTime - now;

        if (remaining <= 0) {
          setTimeLeft(0);
          setAuctionEnded(true);
          setMessage('Auction has ended!');
        } else {
          setTimeLeft(remaining);
        }
      }
    };

    document.addEventListener('visibilitychange', handleVisibilityChange);

    return () => {
      document.removeEventListener('visibilitychange', handleVisibilityChange);
    };
  }, [auction, serverOffset]);

  // 4. FORMAT TIME HELPER
  const formatTime = (milliseconds) => {
    if (milliseconds === null || milliseconds <= 0) return '00:00';
    
    const totalSeconds = Math.floor(milliseconds / 1000);
    const hours = Math.floor(totalSeconds / 3600);
    const minutes = Math.floor((totalSeconds % 3600) / 60);
    const seconds = totalSeconds % 60;

    if (hours > 0) {
      return `${hours}:${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
    }
    return `${minutes.toString().padStart(2, '0')}:${seconds.toString().padStart(2, '0')}`;
  };

  // 5. WEBSOCKET SETUP (existing code)
  useEffect(() => {
    if (socket && authenticated && id) {
      socket.emit('join-auction', id);

      socket.on('bid-placed', (data) => {
        if (data.auctionId == id) {
          setAuction(prev => ({
            ...prev,
            current_price: data.bidAmount,
            bidder_count: parseInt(prev?.bidder_count || 0) + 1
          }));
          setMessage(`New bid: Rp ${data.bidAmount}`);
          setBidAmount(parseInt(data.bidAmount) + 5000);
          
          fetchUserBalance();
        }
      });

      socket.on('bid-success', () => {
        setMessage('Your bid was placed successfully!');
      });

      socket.on('bid-error', (data) => {
        setMessage(`Error: ${data.message}`);
      });

      socket.on('auction-ended', (data) => {
        setAuctionEnded(true);
        setTimeLeft(0);
        setMessage(`Auction ended! Winner: User ${data.winnerId}`);
      });
    }

    return () => {
      if (socket) {
        socket.off('bid-placed');
        socket.off('bid-success');
        socket.off('bid-error');
        socket.off('auction-ended');
      }
    };
  }, [socket, authenticated, id, fetchUserBalance]);

  
  // 6. BID HANDLER
  
  const handlePlaceBid = () => {
    if (!socket || !authenticated) {
      setMessage('Not connected to WebSocket');
      return;
    }

    if (auctionEnded) {
      setMessage('Auction has ended, cannot place bid');
      return;
    }

    socket.emit('place-bid', {
      auctionId: parseInt(id),
      bidAmount: parseInt(bidAmount)
    });
  };

  // 7. RENDER
  if (!auction) return <div>Loading...</div>;

  return (
    <div>
      <h1>Auction Detail</h1>
      <h2>{auction.name || auction.product_name}</h2>
      <p>Current Price: Rp {auction.current_price}</p>
      <p>Total Bidders: {auction.bidder_count}</p>
      <p>Status: {authenticated ? '🟢 Connected' : '🔴 Not connected'}</p>
      <p>Your Balance: Rp {userBalance !== null ? userBalance.toLocaleString() : 'Loading...'}</p>

      {/* COUNTDOWN TIMER */}
      <p style={{ 
        fontSize: '24px', 
        fontWeight: 'bold',
        color: timeLeft !== null && timeLeft < 60000 ? 'red' : 'black'
      }}>
        Time Left: {formatTime(timeLeft)}
      </p>
      
      <hr />
      
      {!auctionEnded ? (
        <>
          <h3>Place Your Bid</h3>
          <input 
            type="number" 
            value={bidAmount}
            onChange={(e) => setBidAmount(e.target.value)}
            placeholder="Enter bid amount"
          />
          <button onClick={handlePlaceBid}>Place Bid</button>
        </>
      ) : (
        <h3 style={{ color: 'red' }}>Auction Ended</h3>
      )}
      
      {message && <p><strong>{message}</strong></p>}
      <BidHistory 
        auctionId={id} 
        socket={socket} 
        currentUserId={currentUserId}
      />
    </div>
  );
}

export default AuctionDetail;