import {
  registerUser,
  loginUser,
  refreshUserSession,
  logoutUser,
  getAuthenticatedUser,
} from "../services/authService.js";

export async function register(req, res, next) {
  try {
    const user = await registerUser(req.body);

    return res.status(201).json({
      success: true,
      message: "Registration successful.",
      data: {
        user,
      },
    });
  } catch (error) {
    next(error);
  }
}

export async function login(req, res, next) {
  try {
    const result = await loginUser(req.body);

    return res.status(200).json({
      success: true,
      message: "Login successful.",
      data: result,
    });
  } catch (error) {
    next(error);
  }
}

export async function refresh(req, res, next) {
  try {
    const result = await refreshUserSession(
      req.body.refreshToken
    );

    return res.status(200).json({
      success: true,
      message: "Session refreshed successfully.",
      data: result,
    });
  } catch (error) {
    next(error);
  }
}

export async function logout(req, res, next) {
  try {
    await logoutUser(req.body.refreshToken);

    return res.status(200).json({
      success: true,
      message: "Logout successful.",
    });
  } catch (error) {
    next(error);
  }
}

export async function getMe(req, res, next) {
  try {
    const user = await getAuthenticatedUser(
      req.auth.userId
    );

    return res.status(200).json({
      success: true,
      message: "Authenticated user retrieved.",
      data: {
        user,
      },
    });
  } catch (error) {
    next(error);
  }
}