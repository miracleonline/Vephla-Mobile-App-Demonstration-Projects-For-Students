import AppError from "../utils/AppError.js";
import { verifyAccessToken } from "../services/tokenService.js";

export function protect(req, res, next) {
  const authorization = req.headers.authorization;

  if (!authorization || !authorization.startsWith("Bearer ")) {
    return next(
      new AppError(
        401,
        "Authentication required."
      )
    );
  }

  const token = authorization.split(" ")[1];

  try {
    const decoded = verifyAccessToken(token);

    if (decoded.type !== "access" || !decoded.sub) {
      return next(
        new AppError(
          401,
          "Invalid access token."
        )
      );
    }

    req.auth = {
      userId: decoded.sub,
    };

    next();
  } catch (error) {
    next(
      new AppError(
        401,
        "Access token is invalid or expired."
      )
    );
  }
}