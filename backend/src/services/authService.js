import bcrypt from "bcrypt";
import { randomUUID } from "node:crypto";
import AppError from "../utils/AppError.js";

import {
  createUser,
  findUserByEmail,
  findUserById,
} from "../repositories/userRepository.js";

import {
  createRefreshSession,
  rotateRefreshSession,
  revokeRefreshSession,
} from "../repositories/refreshSessionRepository.js";

import {
  createAccessToken,
  createRefreshToken,
  verifyRefreshToken,
  decodeToken,
  hashToken,
  getTokenExpiryDate,
} from "./tokenService.js";

const EMAIL_PATTERN = /^[^\s@]+@[^\s@]+\.[^\s@]+$/;

// Return only safe user information.
function publicUser(user) {
  return {
    id: user._id.toString(),
    name: user.name,
    email: user.email,
  };
}

// Create a new token pair.
function createTokenPair(userId, sessionId) {
  const accessToken = createAccessToken(userId);

  const refreshToken = createRefreshToken(
    userId,
    sessionId
  );

  return {
    accessToken,
    refreshToken,
  };
}

// Register a new user.
export async function registerUser({
  name,
  email,
  password,
}) {
  const normalizedName = String(name || "").trim();
  const normalizedEmail = String(email || "")
    .trim()
    .toLowerCase();

  if (!normalizedName || !normalizedEmail || !password) {
    throw new AppError(
      400,
      "Name, email and password are required."
    );
  }

  if (normalizedName.length < 2) {
    throw new AppError(
      400,
      "Name must contain at least two characters."
    );
  }

  if (!EMAIL_PATTERN.test(normalizedEmail)) {
    throw new AppError(
      400,
      "Please provide a valid email address."
    );
  }

  const passwordBytes = Buffer.byteLength(
    password,
    "utf8"
  );

  if (passwordBytes < 8 || passwordBytes > 72) {
    throw new AppError(
      400,
      "Password must contain between 8 and 72 bytes."
    );
  }

  const existingUser = await findUserByEmail(
    normalizedEmail
  );

  if (existingUser) {
    throw new AppError(
      409,
      "An account with this email already exists."
    );
  }

  const hashedPassword = await bcrypt.hash(
    password,
    12
  );

  try {
    const user = await createUser({
      name: normalizedName,
      email: normalizedEmail,
      password: hashedPassword,
    });

    return publicUser(user);
  } catch (error) {
    // Handle simultaneous registration attempts
    // involving the same unique email address.
    if (error.code === 11000) {
      throw new AppError(
        409,
        "An account with this email already exists."
      );
    }

    throw error;
  }
}

// Authenticate an existing user.
export async function loginUser({ email, password }) {
  const normalizedEmail = String(email || "")
    .trim()
    .toLowerCase();

  if (!normalizedEmail || !password) {
    throw new AppError(
      400,
      "Email and password are required."
    );
  }

  const user = await findUserByEmail(
    normalizedEmail,
    true
  );

  if (!user) {
    throw new AppError(
      401,
      "Invalid email or password."
    );
  }

  const passwordMatches = await bcrypt.compare(
    password,
    user.password
  );

  if (!passwordMatches) {
    throw new AppError(
      401,
      "Invalid email or password."
    );
  }

  // Give this login its own refresh session.
  const sessionId = randomUUID();

  const tokens = createTokenPair(
    user._id,
    sessionId
  );

  await createRefreshSession({
    sessionId,
    user: user._id,
    tokenHash: hashToken(tokens.refreshToken),
    expiresAt: getTokenExpiryDate(tokens.refreshToken),
  });

  return {
    ...tokens,
    user: publicUser(user),
  };
}

// Refresh an authenticated session.
export async function refreshUserSession(refreshToken) {
  if (!refreshToken) {
    throw new AppError(
      401,
      "Refresh token is required."
    );
  }

  let decoded;

  try {
    decoded = verifyRefreshToken(refreshToken);
  } catch (error) {
    throw new AppError(
      401,
      "Refresh token is invalid or expired. Please log in again."
    );
  }

  if (
    decoded.type !== "refresh" ||
    !decoded.sid ||
    !decoded.sub
  ) {
    throw new AppError(
      401,
      "Invalid refresh token."
    );
  }

  const user = await findUserById(decoded.sub);

  if (!user) {
    throw new AppError(
      401,
      "The account associated with this session no longer exists."
    );
  }

  // Generate a replacement refresh token for the same session.
  const newTokens = createTokenPair(
    user._id,
    decoded.sid
  );

  // Replace the old token hash only if the existing
  // refresh token is still the active one.
  const updatedSession = await rotateRefreshSession({
    sessionId: decoded.sid,
    userId: user._id,
    oldTokenHash: hashToken(refreshToken),
    newTokenHash: hashToken(newTokens.refreshToken),
    expiresAt: getTokenExpiryDate(newTokens.refreshToken),
  });

  if (!updatedSession) {
    throw new AppError(
      401,
      "Refresh session is no longer valid. Please log in again."
    );
  }

  return {
    ...newTokens,
    user: publicUser(user),
  };
}

// Log out and revoke the current refresh session.
export async function logoutUser(refreshToken) {
  if (!refreshToken) {
    return;
  }

  // Decoding is used only to locate the session.
  // The database hash comparison must also succeed
  // before an active session can be revoked.
  const decoded = decodeToken(refreshToken);

  if (!decoded || !decoded.sid || !decoded.sub) {
    return;
  }

  await revokeRefreshSession({
    sessionId: decoded.sid,
    userId: decoded.sub,
    tokenHash: hashToken(refreshToken),
  });
}

// Retrieve information about the authenticated user.
export async function getAuthenticatedUser(userId) {
  const user = await findUserById(userId);

  if (!user) {
    throw new AppError(
      404,
      "User account not found."
    );
  }

  return publicUser(user);
}