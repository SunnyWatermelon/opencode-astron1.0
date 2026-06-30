import { TextAttributes } from "@opentui/core"
import { For } from "solid-js"
import { useTheme } from "../context/theme"

const lines = [
  "    _        _                  ____          _      ",
  "   / \\   ___| |_ _ __ ___  _ __ / ___|___   __| | ___ ",
  "  / _ \\ / __| __| '__/ _ \\| '_ \\ |   / _ \\ / _` |/ _ \\",
  " / ___ \\\\__ \\ |_| | | (_) | | | | |__| (_) | (_| |  __/",
  "/_/   \\_\\___/\\__|_|  \\___/|_| |_|\\____\\___/ \\__,_|\\___|",
]

export function AstronCodeLogo() {
  const { theme } = useTheme()
  return (
    <box alignItems="center" gap={0}>
      <For each={lines}>
        {(line, index) => (
          <text attributes={TextAttributes.BOLD} fg={index() < 2 ? theme.textMuted : theme.text}>
            {line}
          </text>
        )}
      </For>
    </box>
  )
}
