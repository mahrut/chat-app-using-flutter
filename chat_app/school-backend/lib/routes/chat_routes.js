const express = require('express');
const router = express.Router();
const ChatController = require('../controllers/chat_controller');

router.get('/chats', ChatController.getChats);
router.post('/send-message', ChatController.sendMessage);

module.exports = router;