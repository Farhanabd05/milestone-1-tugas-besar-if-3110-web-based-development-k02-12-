const express = require('express');
const router = express.Router();
const { getAuctions, getAuctionById } = require('../controllers/auctionController');

router.get('/auctions', getAuctions);
router.get('/auctions/:id', getAuctionById);

module.exports = router;