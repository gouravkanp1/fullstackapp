const { validationResult } = require('express-validator');
const User = require('../models/User');
const { generateToken } = require('../middleware/auth');
const https = require('https');
const jwt = require('jsonwebtoken');

// @desc    Register user
// @route   POST /api/auth/register
// @access  Public
exports.register = async (req, res) => {
  console.log('Register attempt received...');
  console.log('Request body:', req.body);
  console.log('Request file:', req.file);

  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      console.log('Validation errors:', errors.array());
      return res.status(400).json({ errors: errors.array() });
    }

    const { email, password, name, gender, occupation } = req.body;

    // Check if user exists
    let user = await User.findOne({ email });
    if (user) {
      console.log(`Registration failed: User with email ${email} already exists.`);
      return res.status(400).json({ message: 'User already exists' });
    }

    // Set profile photo if uploaded
    const profilePhoto = req.file ? req.file.filename : 'default.jpg';
    console.log(`Profile photo set to: ${profilePhoto}`);
    console.log('File upload info:', req.file);

    // Create user
    console.log('Creating user in database...');
    user = await User.create({
      email,
      password,
      name,
      gender,
      occupation,
      profilePhoto
    });
    console.log('User created successfully:', user._id);

    // Generate token
    const token = generateToken(user._id);

    res.status(201).json({
      success: true,
      token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        gender: user.gender,
        occupation: user.occupation,
        profilePhoto: user.profilePhoto
      }
    });
  } catch (err) {
    console.error('--- REGISTRATION ERROR ---');
    console.error(err);
    console.error('--------------------------');
    
    // Provide more detailed error message
    let errorMessage = 'Server error during registration';
    
    // Check for validation errors
    if (err.name === 'ValidationError') {
      errorMessage = Object.values(err.errors).map(val => val.message).join(', ');
    }
    
    // Check for duplicate key error
    if (err.code === 11000) {
      errorMessage = 'Email already exists';
    }
    
    res.status(500).json({ message: errorMessage });
  }
};

// @desc    Login user
// @route   POST /api/auth/login
// @access  Public
exports.login = async (req, res) => {
  try {
    const errors = validationResult(req);
    if (!errors.isEmpty()) {
      return res.status(400).json({ errors: errors.array() });
    }

    const { email, password } = req.body;

    // Check if user exists
    const user = await User.findOne({ email }).select('+password');
    if (!user) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }

    // Check password
    const isMatch = await user.matchPassword(password);
    if (!isMatch) {
      return res.status(401).json({ message: 'Invalid credentials' });
    }

    // Generate token
    const token = generateToken(user._id);

    res.json({
      success: true,
      token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        profilePhoto: user.profilePhoto
      }
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Server error during login' });
  }
};

// @desc    Get current user profile
// @route   GET /api/auth/me
// @access  Private
exports.getMe = async (req, res) => {
  try {
    const user = await User.findById(req.user.id);
    if (!user) {
      return res.status(404).json({ message: 'User not found' });
    }
    res.json({
      success: true,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        gender: user.gender,
        occupation: user.occupation,
        profilePhoto: user.profilePhoto
      }
    });
  } catch (err) {
    console.error(err);
    res.status(500).json({ message: 'Server error while fetching profile' });
  }
};

// Helper to perform HTTPS GET and parse JSON
function httpsGetJson(url) {
  return new Promise((resolve, reject) => {
    https.get(url, (resp) => {
      let data = '';
      resp.on('data', (chunk) => { data += chunk; });
      resp.on('end', () => {
        try {
          const json = JSON.parse(data);
          resolve({ statusCode: resp.statusCode, data: json });
        } catch (e) {
          reject(e);
        }
      });
    }).on('error', (err) => {
      reject(err);
    });
  });
}

// @desc    Login/Register with Google
// @route   POST /api/auth/social/google
// @access  Public
exports.googleLogin = async (req, res) => {
  try {
    const { idToken } = req.body;
    if (!idToken) {
      return res.status(400).json({ message: 'idToken is required' });
    }

    // Verify token via Google tokeninfo endpoint
    const verifyUrl = `https://oauth2.googleapis.com/tokeninfo?id_token=${encodeURIComponent(idToken)}`;
    const result = await httpsGetJson(verifyUrl);
    if (result.statusCode !== 200) {
      return res.status(401).json({ message: 'Invalid Google token' });
    }

    const { email, name, picture, sub } = result.data;
    if (!email) {
      return res.status(400).json({ message: 'Google account has no email' });
    }

    let user = await User.findOne({ email });

    if (!user) {
      user = await User.create({
        email,
        name: name || email.split('@')[0],
        profilePhoto: picture || 'default.jpg',
        gender: 'other',
        occupation: 'Not specified',
        provider: 'google',
        providerId: sub,
      });
    } else if (user && user.provider === 'local') {
      // Upgrade existing local user to link with Google if same email
      user.provider = 'google';
      user.providerId = sub;
      if (picture) user.profilePhoto = picture;
      if (!user.name && name) user.name = name;
      await user.save();
    }

    const token = generateToken(user._id);
    return res.json({
      success: true,
      token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        profilePhoto: user.profilePhoto
      }
    });
  } catch (err) {
    console.error('Google login error', err);
    return res.status(500).json({ message: 'Server error during Google login' });
  }
};

// @desc    Login/Register with Facebook
// @route   POST /api/auth/social/facebook
// @access  Public
exports.facebookLogin = async (req, res) => {
  try {
    const { accessToken } = req.body;
    if (!accessToken) {
      return res.status(400).json({ message: 'accessToken is required' });
    }

    const fields = 'id,name,email,picture.type(large)';
    const fbUrl = `https://graph.facebook.com/me?fields=${encodeURIComponent(fields)}&access_token=${encodeURIComponent(accessToken)}`;
    const result = await httpsGetJson(fbUrl);
    if (result.statusCode !== 200) {
      return res.status(401).json({ message: 'Invalid Facebook token' });
    }

    const { id, name, email, picture } = result.data;
    // Some Facebook accounts may not return email depending on permissions
    const resolvedEmail = email || `${id}@facebook.local`;

    let user = await User.findOne({ email: resolvedEmail });
    if (!user) {
      user = await User.create({
        email: resolvedEmail,
        name: name || email.split('@')[0],
        profilePhoto: picture?.data?.url || 'default.jpg',
        gender: 'other',
        occupation: 'Not specified',
        provider: 'facebook',
        providerId: id,
      });
    } else if (user && user.provider === 'local') {
      user.provider = 'facebook';
      user.providerId = id;
      if (picture?.data?.url) user.profilePhoto = picture.data.url;
      if (!user.name && name) user.name = name;
      await user.save();
    }

    const token = generateToken(user._id);
    return res.json({
      success: true,
      token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        profilePhoto: user.profilePhoto
      }
    });
  } catch (err) {
    console.error('Facebook login error', err);
    return res.status(500).json({ message: 'Server error during Facebook login' });
  }
};

// @desc    Login/Register with Firebase ID token
// @route   POST /api/auth/social/firebase
// @access  Public
exports.firebaseLogin = async (req, res) => {
  try {
    const { idToken } = req.body;
    if (!idToken) return res.status(400).json({ message: 'idToken is required' });

    // Initialize firebase-admin if not already
    let admin;
    try {
      admin = require('firebase-admin');
    } catch (e) {
      console.error('firebase-admin not installed');
      return res.status(500).json({ message: 'Server not configured for Firebase auth' });
    }

    if (!admin.apps.length) {
      // Try multiple ways to initialize firebase-admin so deployment is flexible.
      // 1) If GOOGLE_APPLICATION_CREDENTIALS is set, let firebase-admin use
      //    Application Default Credentials by calling initializeApp() with no args.
      // 2) If FIREBASE_SERVICE_ACCOUNT_JSON is set, use that (raw JSON or base64).
      // 3) If FIREBASE_SERVICE_ACCOUNT_KEY_PATH is set, require() that file.
      const fs = require('fs');
      const path = require('path');
      const gaCred = process.env.GOOGLE_APPLICATION_CREDENTIALS;
      const svcJsonEnv = process.env.FIREBASE_SERVICE_ACCOUNT_JSON;
      let svcPath = process.env.FIREBASE_SERVICE_ACCOUNT_KEY_PATH;

      // Auto-detect a default service account file in the backend folder
      if (!gaCred && !svcJsonEnv && !svcPath) {
        const defaultPath = path.join(__dirname, '..', 'firebase-service-account.json');
        if (fs.existsSync(defaultPath)) {
          svcPath = defaultPath;
          console.log('Auto-detected firebase service account at', defaultPath);
        }
      }

      try {
        if (gaCred) {
          console.log('Initializing firebase-admin using GOOGLE_APPLICATION_CREDENTIALS');
          admin.initializeApp();
          try { globalThis.__FIREBASE_ADMIN_READY = true; } catch(e){}
        } else if (svcJsonEnv) {
          console.log('Initializing firebase-admin using FIREBASE_SERVICE_ACCOUNT_JSON env var');
          let raw = svcJsonEnv;
          // Allow base64-encoded JSON to be provided
          try {
            if (/^[A-Za-z0-9+/=\s]+$/.test(raw) && raw.length > 100 && raw.trim().endsWith('}')) {
              // Looks like raw JSON; leave as-is
            } else {
              // Try base64 decode
              const decoded = Buffer.from(raw, 'base64').toString('utf8');
              raw = decoded;
            }
          } catch (e) {
            // ignore, will try JSON.parse below
          }
          const serviceAccount = JSON.parse(raw);
          admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
          try { globalThis.__FIREBASE_ADMIN_READY = true; } catch(e){}
        } else if (svcPath) {
          console.log('Initializing firebase-admin using FIREBASE_SERVICE_ACCOUNT_KEY_PATH:', svcPath);
          const serviceAccount = require(svcPath);
          admin.initializeApp({ credential: admin.credential.cert(serviceAccount) });
          try { globalThis.__FIREBASE_ADMIN_READY = true; } catch(e){}
        } else {
          console.error('No Firebase admin credentials found in env. Set GOOGLE_APPLICATION_CREDENTIALS or FIREBASE_SERVICE_ACCOUNT_JSON or FIREBASE_SERVICE_ACCOUNT_KEY_PATH');
          return res.status(500).json({ message: 'Server not configured for Firebase admin (missing credentials). See server logs for details.' });
        }
      } catch (initErr) {
        console.error('Failed to initialize firebase-admin:', initErr);
        return res.status(500).json({ message: 'Failed to initialize Firebase admin. Check server configuration.' });
      }
    }

    const decoded = await admin.auth().verifyIdToken(idToken);
    const email = decoded.email;
    const uid = decoded.uid;
    const provider = decoded.firebase?.sign_in_provider || 'firebase';

    if (!email) return res.status(400).json({ message: 'Firebase token missing email' });

    let user = await User.findOne({ email });
    if (!user) {
      user = await User.create({
        email,
        name: decoded.name || email.split('@')[0],
        profilePhoto: decoded.picture || 'default.jpg',
        gender: 'other',
        occupation: 'Not specified',
        provider: provider,
        providerId: uid,
      });
    } else if (user && user.provider === 'local') {
      user.provider = provider;
      user.providerId = uid;
      await user.save();
    }

    const token = generateToken(user._id);
    return res.json({
      success: true,
      token,
      user: {
        id: user._id,
        name: user.name,
        email: user.email,
        profilePhoto: user.profilePhoto,
      }
    });
  } catch (err) {
    console.error('Firebase login error', err);
    return res.status(500).json({ message: 'Server error during Firebase login' });
  }
};