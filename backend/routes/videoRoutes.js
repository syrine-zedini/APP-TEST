const express = require('express');
const router = express.Router();
const videoController = require('../controllers/videoController');

// Routes pour les vidéos
router.get('/', videoController.getAllVideos);
router.get('/top', videoController.getTopVideos);
router.get('/total-views', videoController.getTotalViews);
router.get('/:id', videoController.getVideoById);
router.post('/', videoController.createVideo);
router.post('/import', videoController.importVideos);
router.patch('/:id/stats', videoController.updateVideoStats);

module.exports = router;