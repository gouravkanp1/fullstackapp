const express = require('express');
const multer = require('multer');
const path = require('path');
const { check } = require('express-validator');
const { protect } = require('../middleware/auth');
const { getProfile, updateProfile } = require('../controllers/user.controller');

const router = express.Router();

// Configure multer for file upload
const storage = multer.diskStorage({
  destination: (req, file, cb) => {
    cb(null, path.join(__dirname, '..', 'uploads'));
  },
  filename: (req, file, cb) => {
    const uniqueSuffix = Date.now() + '-' + Math.round(Math.random() * 1E9);
    cb(null, uniqueSuffix + path.extname(file.originalname));
  }
});

const fileFilter = (req, file, cb) => {
  if (file.mimetype.startsWith('image/')) {
    cb(null, true);
  } else {
    cb(new Error('Not an image! Please upload only images.'), false);
  }
};

const upload = multer({
  storage: storage,
  fileFilter: fileFilter,
  limits: {
    fileSize: 1024 * 1024 * 5 // 5MB max file size
  }
});

// Profile update validation
const updateValidation = [
  check('name', 'Name is required').optional().not().isEmpty()
];

// Routes
router.get('/profile', protect, getProfile);
router.put(
  '/update-profile',
  protect,
  upload.single('profilePhoto'),
  updateValidation,
  updateProfile
);

module.exports = router;