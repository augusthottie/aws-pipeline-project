import { describe, it, expect } from 'bun:test';
import request from 'supertest';
import app from '../src/app.js';

describe('API Endpoints', () => {
  describe('GET /health', () => {
    it('should return 200 with healthy status', async () => {
      const res = await request(app).get('/health');
      expect(res.statusCode).toBe(200);
      expect(res.body.status).toBe('healthy');
      expect(res.body).toHaveProperty('timestamp');
      expect(res.body).toHaveProperty('version');
    });
  });

  describe('GET /', () => {
    it('should return welcome message with endpoints', async () => {
      const res = await request(app).get('/');
      expect(res.statusCode).toBe(200);
      expect(res.body).toHaveProperty('message');
      expect(res.body).toHaveProperty('endpoints');
    });
  });

  describe('GET /info', () => {
    it('should return app info', async () => {
      const res = await request(app).get('/info');
      expect(res.statusCode).toBe(200);
      expect(res.body.app).toBe('aws-pipeline-demo');
      expect(res.body).toHaveProperty('uptime');
      expect(res.body).toHaveProperty('node_version');
    });
  });

  describe('GET /deploy-info', () => {
    it('should return deployment info', async () => {
      const res = await request(app).get('/deploy-info');
      expect(res.statusCode).toBe(200);
      expect(res.body).toHaveProperty('deployment_id');
      expect(res.body).toHaveProperty('deployed_at');
    });
  });

  describe('GET /nonexistent', () => {
    it('should return 404 for unknown routes', async () => {
      const res = await request(app).get('/nonexistent');
      expect(res.statusCode).toBe(404);
    });
  });
});