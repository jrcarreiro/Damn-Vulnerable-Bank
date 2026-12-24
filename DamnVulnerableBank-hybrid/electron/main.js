const { app, BrowserWindow, ipcMain, systemPreferences, dialog } = require("electron");
const fs = require("fs");
const net = require("net");
const os = require("os");
const path = require("path");

let mainWindow = null;
let pendingDeepLink = null;

function isDebuggerAttached() {
  return Boolean(process.env.ELECTRON_ENABLE_LOGGING) || process.argv.includes("--inspect") || process.argv.includes("--inspect-brk");
}

function isVirtualMachine() {
  const model = os.cpus()?.[0]?.model || "";
  const release = os.release() || "";
  return /virtual|vmware|qemu|kvm|parallels|virtualbox/i.test(`${model} ${release} ${os.hostname()}`);
}

function isPrivileged() {
  const paths = [
    "/Applications/Cydia.app",
    "/usr/local/bin/frida-server",
    "/usr/lib/frida"
  ];
  if (paths.some((item) => fs.existsSync(item))) {
    return true;
  }
  const probe = "/etc/dvba-root-probe.txt";
  try {
    fs.writeFileSync(probe, "probe");
    fs.unlinkSync(probe);
    return true;
  } catch (_err) {
    return false;
  }
}

function fridaCheck() {
  return new Promise((resolve) => {
    const socket = net.connect({ host: "127.0.0.1", port: 27042 });
    const done = (value) => {
      socket.destroy();
      resolve(value);
    };
    socket.setTimeout(400);
    socket.on("connect", () => done(true));
    socket.on("timeout", () => done(false));
    socket.on("error", () => done(false));
  });
}

async function runLaunchChecks() {
  const messages = [];
  if (isDebuggerAttached()) {
    messages.push("Debug from vm");
  }
  if (isVirtualMachine()) {
    messages.push("Emulator Detected");
  }
  if (!app.isPackaged) {
    messages.push("Debbuger is Running");
  }
  if (isPrivileged()) {
    messages.push("Phone is Rooted");
  }
  const frida = await fridaCheck();
  if (frida) {
    console.log("FRIDA CHECK FRIDA Server DETECTED");
    messages.push("Frida is running");
  } else {
    console.log("FRIDA CHECK FRIDA Server NOT RUNNING");
    messages.push("Frida is NOT running");
  }
  if (messages.length) {
    await dialog.showMessageBox(mainWindow, {
      type: "info",
      title: "Damn Vulnerable Bank",
      message: messages.join("\n")
    });
  }
  if (isPrivileged() || frida) {
    app.quit();
  }
}

function createWindow() {
  mainWindow = new BrowserWindow({
    width: 480,
    height: 820,
    title: "DamnVulnerableBank",
    webPreferences: {
      preload: path.join(__dirname, "preload.js"),
      contextIsolation: true,
      nodeIntegration: false,
      webSecurity: false,
      webviewTag: true,
      allowRunningInsecureContent: true
    }
  });
  mainWindow.loadFile(path.join(__dirname, "..", "renderer", "index.html"));
  mainWindow.webContents.on("did-finish-load", async () => {
    await runLaunchChecks();
    if (pendingDeepLink) {
      mainWindow.webContents.send("deep-link", pendingDeepLink);
      pendingDeepLink = null;
    }
  });
}

function handleDeepLink(url) {
  if (mainWindow && !mainWindow.isDestroyed()) {
    mainWindow.webContents.send("deep-link", url);
  } else {
    pendingDeepLink = url;
  }
}

app.setAsDefaultProtocolClient("dvbamac");

app.on("open-url", (event, url) => {
  event.preventDefault();
  handleDeepLink(url);
});

ipcMain.handle("prompt-touch-id", async (_event, reason) => {
  if (!systemPreferences.canPromptTouchID()) {
    return { ok: false, reason: "No fingerprint sensor" };
  }
  try {
    await systemPreferences.promptTouchID(reason || "User fingerprint to Proceed");
    return { ok: true };
  } catch (_err) {
    return { ok: false, reason: "Authentication failed" };
  }
});

app.whenReady().then(() => {
  createWindow();
  const urlArg = process.argv.find((arg) => arg.startsWith("dvbamac://"));
  if (urlArg) {
    handleDeepLink(urlArg);
  }
});

app.on("window-all-closed", () => {
  app.quit();
});
