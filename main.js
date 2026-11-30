const { app, BrowserWindow, ipcMain, screen, globalShortcut, Tray, Menu, nativeImage } = require('electron');
const path = require('path');

let win;
let tray;
let isMinimized   = false;
let isSettingsOpen = false;
let dragOffset    = { x: 0, y: 0 };

const FULL_SIZE     = { width: 220, height: 320 };
const MINI_SIZE     = { width: 170, height: 52  };
const SETTINGS_SIZE = { width: 220, height: 320 };

function createWindow() {
  const { width: sw } = screen.getPrimaryDisplay().workAreaSize;

  win = new BrowserWindow({
    width:  FULL_SIZE.width,
    height: FULL_SIZE.height,
    x: sw - FULL_SIZE.width - 24,
    y: 24,
    frame:           false,
    transparent:     true,
    alwaysOnTop:     true,
    skipTaskbar:     true,
    resizable:       false,
    hasShadow:       true,
    webPreferences: {
      preload:          path.join(__dirname, 'preload.js'),
      contextIsolation: true,
      nodeIntegration:  false,
    },
  });

  win.setAlwaysOnTop(true, 'screen-saver');
  win.setVisibleOnAllWorkspaces(true, { visibleOnFullScreen: true });
  win.loadFile('index.html');
}

function createTray() {
  const icon = nativeImage.createEmpty();
  tray = new Tray(icon);
  tray.setToolTip('Focus Float');
  const menu = Menu.buildFromTemplate([
    { label: 'Show / Hide', click: () => win.isVisible() ? win.hide() : win.show() },
    { label: 'Always on top', type: 'checkbox', checked: true,
      click: (item) => win.setAlwaysOnTop(item.checked, 'screen-saver') },
    { type: 'separator' },
    { label: 'Quit', click: () => app.quit() },
  ]);
  tray.setContextMenu(menu);
  tray.on('click', () => win.isVisible() ? win.hide() : win.show());
}

app.whenReady().then(() => {
  createWindow();
  createTray();

  globalShortcut.register('CommandOrControl+Shift+Space', () => {
    win.webContents.send('shortcut-playpause');
  });
  globalShortcut.register('CommandOrControl+Shift+H', () => {
    win.isVisible() ? win.hide() : win.show();
  });
});

app.on('will-quit', () => globalShortcut.unregisterAll());
app.on('window-all-closed', () => {});

// ── Window controls ────────────────────────────────────────────────────────

ipcMain.on('minimize-toggle', () => {
  isMinimized = !isMinimized;
  const target = isMinimized ? MINI_SIZE : FULL_SIZE;
  const bounds = win.getBounds();
  const newX   = bounds.x + bounds.width - target.width;
  win.setBounds({ x: newX, y: bounds.y, width: target.width, height: target.height }, true);
});

ipcMain.on('close-window', () => win.hide());

// ── Drag — uses getCursorScreenPoint() for accuracy on all DPI settings ───

ipcMain.on('drag-start', (_, { offsetX, offsetY }) => {
  dragOffset = { x: offsetX, y: offsetY };
});

ipcMain.on('drag-move', () => {
  const cursor = screen.getCursorScreenPoint();
  const { width: sw, height: sh } = screen.getPrimaryDisplay().workAreaSize;
  const bounds = win.getBounds();
  const nx = Math.max(0, Math.min(sw - bounds.width,  cursor.x - dragOffset.x));
  const ny = Math.max(0, Math.min(sh - bounds.height, cursor.y - dragOffset.y));
  win.setPosition(Math.round(nx), Math.round(ny));
});
