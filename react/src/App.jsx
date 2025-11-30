import { BrowserRouter, Routes, Route, Link } from 'react-router-dom';
import { useState, useEffect } from 'react';
import AuctionList from './pages/AuctionList';
import AuctionDetail from './pages/AuctionDetail';
import CreateAuction from './pages/CreateAuction';
function App() {
  const [role, setRole] = useState(null);

  useEffect(() => {
    // Cek role saat aplikasi dimuat
    fetch('/api/get_user_id.php')
      .then(res => res.json())
      .then(data => {
        if (data.success) setRole(data.role);
      })
      .catch(err => console.error(err));
  }, []);
  return (
    <BrowserRouter>
      <nav>
        <Link to="/auctions">Auction List</Link>
        {role === 'SELLER' && (
          <Link to="/create-auction">Create Auction</Link>
        )}
      </nav>
      <Routes>
        <Route path="/auctions" element={<AuctionList />} />
        <Route path="/auction/:id" element={<AuctionDetail />} />
        <Route path="/create-auction" element={
            role === 'SELLER' ? <CreateAuction /> : <div>Akses Ditolak: Khusus Seller</div>
        } />
      </Routes>
    </BrowserRouter>
  );
}

export default App;