function mobileError(response, status, code, error) {
  return response.status(status).json({ error, code });
}

module.exports = { mobileError };
