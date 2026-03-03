const express = require('express');
const app = express();

app.use(express.json());

// Health check endpoint - critical for ALB health checks and CodeDeploy
app.get('/health', (req, res) => {
  res.status(200).json({
    status: 'healthy',
    timestamp: new Date().toISOString(),
    version: process.env.APP_VERSION || '1.0.0',
    environment: process.env.NODE_ENV || 'development',
  });
});

// Root endpoint
app.get('/', (req, res) => {
  res.json({
    message: 'AWS CI/CD Pipeline Demo API and Architecture',
    message: 'AWS CI/CD Pipeline Demo API - v2 Blue/Green Deploy',
    author: 'Jessica Chioma Chimex',
    endpoints: {
      health: '/health',
      info: '/info',
      deploy: '/deploy-info',
    },
  });
});

// Info endpoint - useful for verifying which version is running during blue/green
app.get('/info', (req, res) => {
  res.json({
    app: 'aws-pipeline-demo',
    version: process.env.APP_VERSION || '1.0.0',
    node_version: process.version,
    uptime: process.uptime(),
    memory: process.memoryUsage(),
  });
});

// Deploy info - shows deployment metadata (populated by CodeDeploy env vars)
app.get('/deploy-info', (req, res) => {
  res.json({
    deployment_id: process.env.DEPLOYMENT_ID || 'local',
    deployment_group: process.env.DEPLOYMENT_GROUP_NAME || 'local',
    lifecycle_event: process.env.LIFECYCLE_EVENT || 'none',
    deployed_at: process.env.DEPLOYED_AT || new Date().toISOString(),
  });
});

module.exports = app;
