import crypto from "node:crypto";
import jwt from "jsonwebtoken";

function getSecret(name) {
  const secret = process.env[name];

  if (!secret) {
    throw new Error(`${name} is not configured.`);
  }

  return secret;
}

// Generate a short-lived access token.
export function createAccessToken(userId) {
  return jwt.sign(
    {
      type: "access",
    },
    getSecret("JWT_ACCESS_SECRET"),
    {
      subject: String(userId),
      expiresIn: process.env.ACCESS_TOKEN_TTL || "15m",
      algorithm: "HS256",
    }
  );
}

// Generate a refresh token for a specific session.
export function createRefreshToken(userId, sessionId) {
  return jwt.sign(
    {
      type: "refresh",
      sid: sessionId,
    },
    getSecret("JWT_REFRESH_SECRET"),
    {
      subject: String(userId),
      expiresIn: process.env.REFRESH_TOKEN_TTL || "7d",
      algorithm: "HS256",
    }
  );
}

// Verify an access token.
export function verifyAccessToken(token) {
  return jwt.verify(
    token,
    getSecret("JWT_ACCESS_SECRET"),
    {
      algorithms: ["HS256"],
    }
  );
}

// Verify a refresh token.
export function verifyRefreshToken(token) {
  return jwt.verify(
    token,
    getSecret("JWT_REFRESH_SECRET"),
    {
      algorithms: ["HS256"],
    }
  );
}

// Decode a token without verifying its signature.
export function decodeToken(token) {
  return jwt.decode(token);
}

// Hash a refresh token before database storage.
export function hashToken(token) {
  return crypto
    .createHash("sha256")
    .update(token)
    .digest("hex");
}

// Obtain the expiry date from a signed token.
export function getTokenExpiryDate(token) {
  const decoded = decodeToken(token);

  if (!decoded || !decoded.exp) {
    throw new Error("Unable to determine token expiry.");
  }

  return new Date(decoded.exp * 1000);
}