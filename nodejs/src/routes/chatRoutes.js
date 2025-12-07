const express = require('express');
const router = express.Router();
const { getChatRooms, getChatMessages, initiateChat } = require('../controllers/chatController');

router.get('/chats', getChatRooms);
router.get('/chats/:roomId/messages', getChatMessages);
router.post('/chats/initiate', initiateChat);

module.exports = router;