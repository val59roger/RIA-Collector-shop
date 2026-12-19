
import { describe, expect, it } from 'vitest';

import { routes } from './app.routes';

describe('routes', () => {

  it('should export an array of routes', () => {
    expect(Array.isArray(routes)).toBe(true);
  });

  it('should contain valid route definitions', () => {
    expect(
      routes.every(route => typeof route.path === 'string')
    ).toBe(true);
  });

});
