const express = require('express');
const router = express.Router();
const AnnouncementController = require('../controllers/announcement_controller');

router.get('/announcements', AnnouncementController.getAnnouncements);
router.get('/notifications', AnnouncementController.getNotifications);
router.post('/create-announcement', AnnouncementController.createAnnouncement);

module.exports = router;