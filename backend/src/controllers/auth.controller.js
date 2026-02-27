import bcrypt from 'bcrypt';
import jwt from 'jsonwebtoken';
import User from '../models/User.js';
import { env } from '../config/env.js';
import Session from '../models/Session.js';
import crypto from 'crypto';
import { generateAccessToken, generateRefreshToken, newTokenId } from '../utils/tokens.js';
import { sendResetEmail } from '../utils/sendResetEmail.js';
import PasswordReset from '../models/passwordReset.model.js';


export const register = async (req, res) => {
  try {
    const { username, email, password } = req.body;

    const existing = await User.findOne({ email });
    if (existing)
      return res.status(409).json({ message: 'Email already registered' });

    const hashedPassword = await bcrypt.hash(password, 10);

    const user = await User.create({
      username,
      email,
      password: hashedPassword,
      role: 'USER' // Ensure default role is set
    });

    // 1. Generate Session ID (jti)
    const tokenId = newTokenId();

    // 2. Create the Session in DB (allows logout/refresh later)
    await Session.create({
      userId: user._id,
      tokenId,
      expiresAt: new Date(Date.now() + 1 * 24 * 60 * 60 * 1000), // 1 day
    });

    // 3. Generate BOTH tokens using your utils
    const accessToken = generateAccessToken(user._id, user.role);
    const refreshToken = generateRefreshToken(user._id, tokenId);

    // 4. Return the exact structure the Flutter AuthToken model expects
    res.status(201).json({
      message: 'User registered successfully',
      accessToken,
      refreshToken,
      role: user.role
    });

  } catch (err) {
    res.status(500).json({
      message: 'Internal Server Error while Registering...',
      error: err.message
    });
  }
};



export const login = async (req, res) => {
  const { email, password } = req.body;
  const user = await User.findOne({ email });

  if (!user) return res.status(401).json({ message: 'Invalid credentials' });

  const valid = await bcrypt.compare(password, user.password);
  if (!valid) return res.status(401).json({ message: 'Invalid password credentials' });

  const tokenId = newTokenId();

  await Session.create({
    userId: user._id,
    tokenId,
    expiresAt: new Date(Date.now() + 1 * 24 * 60 * 60 * 1000),
  });

  const accessToken = generateAccessToken(user._id, user.role);
  const refreshToken = generateRefreshToken(user._id, tokenId);

  res.json({
    accessToken,
    refreshToken,
    role: user.role,
    user: { 
      username: user.username,
      email: user.email,
    }
  });
};


export const refresh = async (req, res) => {
  const { refreshToken } = req.body;
  if (!refreshToken) return res.status(401).json({ message: 'No token' });

  try {
    const payload = jwt.verify(refreshToken, env.jwtRefreshSecret);
    const session = await Session.findOne({ tokenId: payload.jti });

    if (!session || session.revoked) {
      if (session) await Session.updateMany({ userId: payload.id }, { revoked: true });
      return res.status(403).json({ message: 'Session compromised' });
    }

    session.revoked = true;
    await session.save();

    const user = await User.findById(payload.id); // Get user to keep role info
    const newTokenIdValue = newTokenId();

    await Session.create({
      userId: payload.id,
      tokenId: newTokenIdValue,
      expiresAt: new Date(Date.now() + 1 * 24 * 60 * 60 * 1000),
    });

    // FIX: Pass user.role here
    const newAccess = generateAccessToken(user._id, user.role);
    const newRefresh = generateRefreshToken(user._id, newTokenIdValue);

    res.json({ accessToken: newAccess, refreshToken: newRefresh });
  } catch (err) {
    res.status(401).json({ message: 'Invalid refresh token' });
  }
};


export const logout = async (req, res) => {
  const { refreshToken } = req.body;

  try {
    const payload = jwt.verify(refreshToken, env.jwtRefreshSecret);
    await Session.updateOne({ tokenId: payload.jti }, { revoked: true });
  } catch { }

  res.json({ message: 'Logged out' });
};


export const requestPasswordReset = async (req, res) => {
  try {

    const { email } = req.body; const user = await User.findOne({ email });

    if (!user) { return res.json({ message: 'If your email exists, a reset link will be sent out.' }); }

    const resetToken = crypto.randomBytes(32).toString('hex');

    const hashedToken = crypto.createHash('sha256').update(resetToken).digest('hex');


    const resetRequest = new PasswordReset({
      userId: user._id,
      email: user.email,
      token: hashedToken,
      expiresAt: new Date(Date.now() + 60 * 60 * 1000),
    });


    await resetRequest.save();

    await sendResetEmail(user.email, resetToken);
    res.json({
      message: 'If that email exists, a reset link has been sent.'
    });

  } catch (err) { res.status(500).json({ message: 'Password reset failed', error: err.message }); }
};

export const validate = async (req, res) => {
  const { token } = req.query;
  if (!token) {
    return res.status(400).json({ message: 'Token missing' });
  }

  try {
    const resetRequest = await PasswordReset.findOne({ token });

    if (!resetRequest) {
      return res.status(404).json({ message: 'Invalid token' });
    }

    if (resetRequest.expiresAt < new Date()) {
      return res.status(400).json({ message: 'Token expired' });
    }

    return res.status(200).json({ valid: true });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Server error' });
  }
};

export const getPasswordConfirm = async (req, res) => {
  const { token } = req.query;

  if (!token) {
    return res.status(400).json({ message: 'Token missing' });
  }

  try {
    const hashedToken = crypto.createHash('sha256').update(token).digest('hex');

    // Find the token in the database
    const resetRequest = await PasswordReset.findOne({ token: hashedToken });

    if (!resetRequest) {
      return res.status(404).json({ message: 'Invalid or expired token' });
    }

    // If the token is valid, respond with the status
    if (resetRequest.expiresAt < new Date()) {
      return res.status(400).json({ message: 'Token expired' });
    }

    // Token is valid, so render a form for resetting the password
    return res.status(200).json({ message: 'Token valid. Proceed with password reset.' });
  } catch (err) {
    console.error(err);
    return res.status(500).json({ message: 'Server error during token validation' });
  }
};

export const validateResetPasswordToken = async (req, res) => {
  const { token } = req.query;
  console.log("➡️ Received validate request with token:", token);
  if (!token) return res.status(400).json({ message: 'Token missing' });

  try {
    // FIX: Must hash before finding
    const hashedToken = crypto.createHash('sha256').update(token).digest('hex');
    const resetRequest = await PasswordReset.findOne({ token: hashedToken });

    if (!resetRequest) return res.status(404).json({ message: 'Invalid token' });
    if (resetRequest.expiresAt < new Date()) return res.status(400).json({ message: 'Token expired' });

    return res.status(200).json({ valid: true });
  } catch (err) {
    return res.status(500).json({ message: 'Server error' });
  }
};



export const confirmPasswordReset = async (req, res) => {
  try {
    const { token, newPassword } = req.body;

    const hashedToken = crypto
      .createHash('sha256')
      .update(token)
      .digest('hex');

    const resetRecord = await PasswordReset.findOne({
      token: hashedToken,
      expiresAt: { $gt: new Date() }
    });

    if (!resetRecord) {
      return res.status(400).json({ message: 'Invalid or expired token' });
    }

    const hashedPassword = await bcrypt.hash(newPassword, 10); // Hash password first

    await User.findByIdAndUpdate(
      resetRecord.userId,
      { password: hashedPassword },
      { new: true }
    );

    await PasswordReset.deleteOne({ _id: resetRecord._id });

    await Session.updateMany(
      { userId: resetRecord.userId },
      { revoked: true }
    );

    res.status(200).json({ message: 'Password reset successfully' });
  } catch (error) {
    res.status(500).json({ message: 'Server error during password reset' });
  }
};


