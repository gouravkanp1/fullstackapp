const express = require('express');
const router = express.Router();
const { register, login, getMe, googleLogin, facebookLogin, firebaseLogin } = require('../controllers/auth.controller');
const { forgotPassword, resetPassword } = require('../controllers/password.controller');
const { protect } = require('../middleware/auth');
const upload = require('../middleware/upload');

router.post('/register', upload.single('profilePhoto'), register);
router.post('/login', login);
router.get('/me', protect, getMe);
router.post('/forgotpassword', forgotPassword);
router.put('/resetpassword/:resettoken', resetPassword);
// Social auth
router.post('/social/google', googleLogin);
router.post('/social/facebook', facebookLogin);
router.post('/social/firebase', firebaseLogin);

module.exports = router;