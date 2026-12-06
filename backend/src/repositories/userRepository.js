import User from "../models/User.js";

export function findUserByEmail(email, includePassword = false) {
  const query = User.findOne({ email });

  if (includePassword) {
    query.select("+password");
  }

  return query;
}

export function findUserById(userId) {
  return User.findById(userId);
}

export function createUser(userData) {
  return User.create(userData);
}