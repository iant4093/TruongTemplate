import '../theme/themes';
import React from 'react';
import ReactDOM from 'react-dom/client';
import { TrayApp } from './TrayApp';
import '../styles/theme.css';
import '../styles/motion.css';
import '../blockPrint';
import { installMotion } from '../lib/motion';
import { installAppShell } from '../lib/appShell';

installMotion();
installAppShell({ appName: 'App' });

// The popover has no use for the web view's Reload / Inspect menu.
document.addEventListener('contextmenu', (event) => event.preventDefault());

ReactDOM.createRoot(document.getElementById('tray-root') as HTMLElement).render(
  <React.StrictMode>
    <TrayApp />
  </React.StrictMode>,
);
