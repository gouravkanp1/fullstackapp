const { validationResult } = require('express-validator');
const User = require('../models/User');
const { generateToken } = require('../middleware/auth');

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