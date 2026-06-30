const { contextBridge, ipcRenderer } = require("electron")

contextBridge.exposeInMainWorld("astron", {
  paths: () => ipcRenderer.invoke("astron:paths"),
  start: (size) => ipcRenderer.send("astron:pty:start", size),
  input: (data) => ipcRenderer.send("astron:pty:input", data),
  resize: (size) => ipcRenderer.send("astron:pty:resize", size),
  onData: (callback) => {
    const handler = (_event, data) => callback(data)
    ipcRenderer.on("astron:pty:data", handler)
    return () => ipcRenderer.off("astron:pty:data", handler)
  },
  onExit: (callback) => {
    const handler = (_event, exit) => callback(exit)
    ipcRenderer.on("astron:pty:exit", handler)
    return () => ipcRenderer.off("astron:pty:exit", handler)
  },
})
