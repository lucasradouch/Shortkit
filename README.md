# Shortkit

Shortkit is a custom command running tool for macOS.

[lucasradouch.com/shortkit](https://lucasradouch.com/shortkit)

## System Requirements

* Apple Silicon or Intel Mac
* macOS 12.4 or later
* Permission to run each command

## Installation

Download [Shortkit.zip](https://github.com/lucasradouch/Shortkit/releases/latest/download/Shortkit.zip).

The zip is not signed with an Apple certificate. Unzip it, move Shortkit to the Applications folder, then right-click Shortkit and choose Open the first time.

## How to Use Shortkit

Shortkit lives in the menu bar. The menu lists your commands, then Settings, then Quit. Click a command to run it. Choose Settings to open the window.

The icon flashes green when a command exits cleanly, yellow when it exits with an error, and red when the command cannot be run.

### Adding a Command

1. Open Settings from the menu bar
2. On the Commands tab, click the plus button
3. Enter a name and the command
4. Save

Drag a row to change its place in the menu. Use the gear to edit a command and the minus button to delete it. Each row has a status light for the last result.

Commands run in a shell as you. There is no window for typing a password or answering a prompt, so a command that waits for input will fail. Try the command in Terminal first if you are not sure.

Example commands:

| Name | Command |
| --- | --- |
| Say Hi | `say hi` |
| Open Google | `open "https://google.com"` |
| Open Mail | `open -a "Mail"` |
| Run a Shortcut | `shortcuts run "Shortcut Name"` |
| Run a Script | `/Users/username/scripts/script.sh` |

To run a script file, save it, make it executable with `chmod +x`, and put that path in the command.

### Log

The Log tab lists recent runs. Clear removes the list. Shortkit keeps the latest 300 lines.

### Settings

* Profile. Import or export the command list as a file.
* Open at Login. Launch Shortkit when you sign in. If macOS needs approval, use the System Settings button.
* Notifications. Turn on Show Notifications. The System Settings button asks macOS for permission. If the app was removed from Notification settings, that request puts the prompt back. If it is still off, System Settings opens.
* Sound. Glass when a command finishes, Basso when it fails.

## Troubleshooting

1. Check the Log tab for the message from the last run
2. Run the same command in Terminal
3. Confirm the command does not ask for a password or other input
4. Quit Shortkit and open it again

## Uninstallation

1. Quit Shortkit
2. Remove it from Login Items if you added it
3. Move Shortkit to the Trash

Shortkit is released under the [MIT License](LICENSE).

Lucas Radouch  
[@lucasradouch](https://x.com/lucasradouch)  
[dev@lucasradouch.com](mailto:dev@lucasradouch.com)
