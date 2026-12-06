export function errorHandler(err, req, res, next) {
  let statusCode = err.statusCode || 500;

  let message =
    err.message || "An unexpected server error occurred.";

  if (err.code === 11000) {
    statusCode = 409;
    message = "An account with this email already exists.";
  }

  if (err.name === "ValidationError") {
    statusCode = 400;
    message = "Submitted data is invalid.";
  }

  if (statusCode >= 500) {
    console.error(err);
    message = "An unexpected server error occurred.";
  }

  return res.status(statusCode).json({
    success: false,
    message,
  });
}