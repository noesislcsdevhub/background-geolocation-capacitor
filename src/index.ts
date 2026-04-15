import { registerPlugin } from '@capacitor/core';

import type { BackgroundGeolocationPlugin } from './definitions';

// Plugin name MUST remain "BackgroundGeolocation" so that OutSystems consumer
// code that previously called cordova.exec(..., "BackgroundGeolocation", ...)
// can be transparently dispatched to either runtime by an OS-level wrapper.
const BackgroundGeolocation = registerPlugin<BackgroundGeolocationPlugin>('BackgroundGeolocation', {
  web: () => import('./web').then((m) => new m.BackgroundGeolocationWeb()),
});

export * from './definitions';
export { BackgroundGeolocation };
