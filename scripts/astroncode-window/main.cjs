const path = require("node:path")
const os = require("node:os")
const fs = require("node:fs")
const { pathToFileURL } = require("node:url")
const electron = require("electron")

const root = path.resolve(__dirname, "../..")
const pty = require(path.join(root, "packages/desktop/node_modules/@lydell/node-pty"))
const appArgs = process.argv.slice(2)

let win
let child

function bunPath() {
  if (process.env.BUN_PATH) return process.env.BUN_PATH
  const local = path.join(os.homedir(), ".local/bin/bun")
  if (fs.existsSync(local)) return local
  return "bun"
}

function createWindow() {
  win = new electron.BrowserWindow({
    width: 1600,
    height: 960,
    minWidth: 1000,
    minHeight: 650,
    title: "AstronCode",
    backgroundColor: "#050505",
    show: false,
    webPreferences: {
      preload: path.join(__dirname, "preload.cjs"),
      contextIsolation: true,
      nodeIntegration: false,
    },
  })

  win.once("ready-to-show", () => {
    win.show()
    win.focus()
  })
  win.on("closed", () => {
    stopPty()
    win = undefined
  })
  void win.loadFile(path.join(__dirname, "renderer.html"))
}

function stopPty() {
  if (!child) return
  child.kill()
  child = undefined
}

electron.app.setName("AstronCode")
electron.app.whenReady().then(createWindow)
electron.app.on("window-all-closed", () => {
  stopPty()
  electron.app.quit()
})

electron.ipcMain.handle("astron:paths", () => ({
  ghosttyModule: pathToFileURL(path.join(root, "packages/app/node_modules/ghostty-web/dist/ghostty-web.js")).href,
}))

electron.ipcMain.on("astron:pty:start", (event, size) => {
  stopPty()

  child = pty.spawn("sh", ["scripts/run-opencode-mass.sh", bunPath(), "run", "dev", ...appArgs], {
    name: "xterm-256color",
    cwd: root,
    cols: Number.isSafeInteger(size?.cols) ? size.cols : 160,
    rows: Number.isSafeInteger(size?.rows) ? size.rows : 48,
    env: {
      ...process.env,
      FORCE_COLOR: "1",
      TERM: "xterm-256color",
      COLORTERM: "truecolor",
      ASTRONCODE_WINDOW: "1",
      ASTRONCODE_SKIP_PLUGIN_INSTALL: "1",
      ASTRONCODE_WELCOME_DISABLE: "1",
    },
  })

  child.onData((data) => event.sender.send("astron:pty:data", data))
  child.onExit((exit) => {
    event.sender.send("astron:pty:exit", exit)
    child = undefined
  })
})

electron.ipcMain.on("astron:pty:input", (_event, data) => {
  if (!child || typeof data !== "string") return
  child.write(data)
})

electron.ipcMain.on("astron:pty:resize", (_event, size) => {
  if (!child) return
  if (!Number.isSafeInteger(size?.cols) || !Number.isSafeInteger(size?.rows)) return
  if (size.cols < 2 || size.rows < 2) return
  child.resize(size.cols, size.rows)
})
