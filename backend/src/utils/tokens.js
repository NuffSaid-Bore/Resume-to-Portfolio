import jwt from 'jsonwebtoken';
import { randomUUID } from 'crypto';
import { env } from '../config/env.js';

if (!env.jwtSecret || !env.jwtRefreshSecret) {
  throw new Error("JWT secrets are missing in environment variables!");
}


export const generateAccessToken = (userId, role) =>
  jwt.sign({ id: userId, role }, env.jwtSecret, { expiresIn: '1h' });

export const generateRefreshToken = (userId, tokenId) =>
  jwt.sign(
    { id: userId, jti: tokenId },
    env.jwtRefreshSecret,
    { expiresIn: '1d' }
  );

export const newTokenId = () => randomUUID();
export const verifyAccessToken = (token) => jwt.verify(token, env.jwtSecret);
export const verifyRefreshToken = (token) =>
  jwt.verify(token, env.jwtRefreshSecret);
