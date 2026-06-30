const container = document.getElementById("terminal")
const status = document.getElementById("status")
const paths = await window.astron.paths()
const mod = await import(paths.ghosttyModule)
const ghostty = await mod.Ghostty.load()
const term = new mod.Terminal({
  cursorBlink: true,
  cursorStyle: "bar",
  fontSize: 16,
  fontFamily: 'ui-monospace, SFMono-Regular, "SF Mono", Menlo, Consolas, "Liberation Mono", monospace',
  allowTransparency: false,
  convertEol: false,
  scrollback: 10000,
  theme: {
    background: "#050505",
    foreground: "#d4d4d4",
    cursor: "#ffffff",
    selectionBackground: "#ffffff40",
  },
  ghostty,
})
const fit = new mod.FitAddon()

function safeDispose(value) {
  if (!value || typeof value.dispose !== "function") return
  value.dispose()
}

function resize() {
  fit.fit()
  window.astron.resize({ cols: term.cols, rows: term.rows })
}

term.loadAddon(fit)
term.open(container)
term.focus()
fit.fit()

const removeData = window.astron.onData((data) => {
  status.textContent = ""
  term.write(data)
})
const removeExit = window.astron.onExit((exit) => {
  status.textContent = `AstronCode exited with code ${exit.exitCode ?? "unknown"}`
})
const dataDisposable = term.onData((data) => window.astron.input(data))
const resizeDisposable = term.onResize((size) => window.astron.resize(size))

window.addEventListener("resize", resize)
container.addEventListener("pointerdown", () => term.focus())
document.addEventListener("visibilitychange", () => {
  if (!document.hidden) resize()
})
window.addEventListener("beforeunload", () => {
  removeData()
  removeExit()
  safeDispose(dataDisposable)
  safeDispose(resizeDisposable)
  safeDispose(fit)
  term.dispose()
})

if (document.fonts) {
  void document.fonts.ready.then(resize)
}

window.astron.start({ cols: term.cols, rows: term.rows })
