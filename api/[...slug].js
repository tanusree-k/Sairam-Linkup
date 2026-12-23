// api/[...slug].js - Catch-all Vercel Serverless route delegating to api/index.js
const handler = require('./index');

module.exports = handler;
