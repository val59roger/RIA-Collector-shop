
import { TestBed } from '@angular/core/testing';
import { Router } from '@angular/router';
import { describe, expect, it, afterEach } from 'vitest';

import { appConfig } from './app.config';
import { routes } from './app.routes';

describe('appConfig', () => {

  afterEach(() => {
    TestBed.resetTestingModule();
  });

  it('should define application providers', () => {
    expect(appConfig.providers).toBeDefined();
    expect(appConfig.providers.length).toBeGreaterThan(0);
  });

  it('should provide the Angular Router', () => {
    TestBed.configureTestingModule({
      providers: [...appConfig.providers]
    });

    const router = TestBed.inject(Router);

    expect(router).toBeDefined();
    expect(router.config).toEqual(routes);
  });

});
