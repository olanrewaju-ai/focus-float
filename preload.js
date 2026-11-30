const { contextBridge, ipcRenderer } = require('electron');

contextBridge.exposeInMainWorld('api', {
  minimizeToggle: ()               => ipcRenderer.send('minimize-toggle'),
  closeWindow:    ()               => ipcRenderer.send('close-window'),
  dragStart:      (ox, oy)         => ipcRenderer.send('drag-start', { offsetX: ox, offsetY: oy }),
  dragMove:       ()               => ipcRenderer.send('drag-move'),
  onShortcut:     (cb)             => ipcRenderer.on('shortcut-playpause', cb),
});
