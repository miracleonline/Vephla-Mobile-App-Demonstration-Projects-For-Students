import RefreshSession from "../models/RefreshSession.js";

export function createRefreshSession(sessionData) {
  return RefreshSession.create(sessionData);
}

export function rotateRefreshSession({
  sessionId,
  userId,
  oldTokenHash,
  newTokenHash,
  expiresAt,
}) {
  return RefreshSession.findOneAndUpdate(
    {
      sessionId,
      user: userId,
      tokenHash: oldTokenHash,
      revokedAt: null,
      expiresAt: { $gt: new Date() },
    },
    {
      $set: {
        tokenHash: newTokenHash,
        expiresAt,
      },
    },
    {
      new: true,
    }
  );
}

export function revokeRefreshSession({
  sessionId,
  userId,
  tokenHash,
}) {
  return RefreshSession.findOneAndUpdate(
    {
      sessionId,
      user: userId,
      tokenHash,
      revokedAt: null,
    },
    {
      $set: {
        revokedAt: new Date(),
      },
    },
    {
      new: true,
    }
  );
}