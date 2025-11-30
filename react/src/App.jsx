import { BrowserRouter, Routes, Route, Link } from 'react-router-dom';
import AuctionList from './pages/AuctionList';
import AuctionDetail from './pages/AuctionDetail';
import CreateAuction from './pages/CreateAuction';
function App() {
  return (
    <BrowserRouter>
      <nav>
        <Link to="/auctions">Auction List</Link>
        <Link to="/create-auction">Create Auction</Link>
      </nav>
      <Routes>
        <Route path="/auctions" element={<AuctionList />} />
        <Route path="/auction/:id" element={<AuctionDetail />} />
        <Route path="/create-auction" element={<CreateAuction />} />
      </Routes>
    </BrowserRouter>
  );
}

export default App;