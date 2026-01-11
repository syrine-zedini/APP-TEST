const Video = require('../models/Video');

// Obtenir toutes les vidéos
exports.getAllVideos = async (req, res) => {
  try {
    const videos = await Video.find().sort({ createdAt: -1 });
    res.json(videos);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Obtenir une vidéo par ID
exports.getVideoById = async (req, res) => {
  try {
    const video = await Video.findById(req.params.id);
    if (!video) {
      return res.status(404).json({ message: 'Vidéo non trouvée' });
    }
    res.json(video);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Créer une vidéo
exports.createVideo = async (req, res) => {
  try {
    const video = new Video(req.body);
    await video.save();
    res.status(201).json(video);
  } catch (error) {
    res.status(400).json({ message: error.message });
  }
};

// Mettre à jour les statistiques
exports.updateVideoStats = async (req, res) => {
  try {
    const { action } = req.body;
    const videoId = req.params.id;
    const userId = req.body.userId; // Dans un vrai projet, ce serait extrait du token JWT

    const video = await Video.findById(videoId);
    if (!video) {
      return res.status(404).json({ message: 'Vidéo non trouvée' });
    }

    // Vérifier si l'utilisateur a déjà interagi
    const hasLiked = video.likedBy.includes(userId);
    const hasDisliked = video.dislikedBy.includes(userId);

    if (action === 'view') {
      video.views += 1;
    } else if (action === 'like') {
      if (hasLiked) {
        return res.status(400).json({ message: 'Vous avez déjà liké cette vidéo' });
      }
      
      // Retirer le dislike si présent
      if (hasDisliked) {
        video.dislikes -= 1;
        video.dislikedBy.pull(userId);
      }
      
      video.likes += 1;
      video.likedBy.push(userId);
    } else if (action === 'dislike') {
      if (hasDisliked) {
        return res.status(400).json({ message: 'Vous avez déjà disliké cette vidéo' });
      }
      
      // Retirer le like si présent
      if (hasLiked) {
        video.likes -= 1;
        video.likedBy.pull(userId);
      }
      
      video.dislikes += 1;
      video.dislikedBy.push(userId);
    }

    await video.save();
    res.json(video);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Obtenir les vidéos les plus populaires
exports.getTopVideos = async (req, res) => {
  try {
    const videos = await Video.find().sort({ likes: -1 }).limit(10);
    res.json(videos);
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Obtenir le nombre total de vues
exports.getTotalViews = async (req, res) => {
  try {
    const result = await Video.aggregate([
      {
        $group: {
          _id: null,
          totalViews: { $sum: "$views" }
        }
      }
    ]);
    
    const totalViews = result.length > 0 ? result[0].totalViews : 0;
    res.json({ totalViews });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};

// Importer les vidéos depuis JSON
exports.importVideos = async (req, res) => {
  try {
    const videosData = req.body;
    
    // Vider la collection existante
    await Video.deleteMany({});
    
    // Insérer les nouvelles vidéos
    const videos = await Video.insertMany(videosData);
    
    res.json({ 
      message: `${videos.length} vidéos importées avec succès`,
      videos 
    });
  } catch (error) {
    res.status(500).json({ message: error.message });
  }
};