const { contextBridge, ipcRenderer } = require("electron");

contextBridge.exposeInMainWorld("dvb", {
  promptTouchID: (reason) => ipcRenderer.invoke("prompt-touch-id", reason),
  onDeepLink: (handler) => {
    ipcRenderer.on("deep-link", (_event, url) => handler(url));
  }
});
