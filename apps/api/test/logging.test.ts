import assert from 'node:assert/strict';
import type { IncomingMessage } from 'node:http';
import { describe, it } from 'node:test';
import { loggerOptions } from '../src/logging/loggerOptions.js';
import { TEST_CONFIG } from './support/testApp.js';

interface HttpOptions {
  autoLogging: { ignore(request: IncomingMessage): boolean };
  serializers: { req(request: unknown): unknown; res(response: unknown): unknown };
}

const http = loggerOptions(TEST_CONFIG).pinoHttp as unknown as HttpOptions;

describe('request logs', () => {
  it('keep only id, method and path of a request', () => {
    const logged = http.serializers.req({
      id: 'b1d8f2a4-6c3e-4f5a-9b7d-1e2f3a4b5c6d',
      method: 'POST',
      url: '/v1/health-imports?debug=1',
      headers: { authorization: 'Bearer secret-token' },
      body: { records: [{ kind: 'heart_rate', bpm: 71 }] },
    });
    assert.deepEqual(logged, { id: 'b1d8f2a4-6c3e-4f5a-9b7d-1e2f3a4b5c6d', method: 'POST', path: '/v1/health-imports' });
    assert.deepEqual(http.serializers.res({ statusCode: 200, body: { results: [] } }), { statusCode: 200 });
  });

  it('skip only the health check, not uploads whose path starts the same way', () => {
    const request = (url: string) => ({ url }) as IncomingMessage;
    assert.equal(http.autoLogging.ignore(request('/v1/health')), true);
    assert.equal(http.autoLogging.ignore(request('/v1/health?probe=1')), true);
    assert.equal(http.autoLogging.ignore(request('/v1/health-imports')), false);
    assert.equal(http.autoLogging.ignore(request('/v1/sync/batch')), false);
  });
});
