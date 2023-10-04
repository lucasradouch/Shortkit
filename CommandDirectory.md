# Shortkit Command Directory

This is a directory of useful commands that Shortkit can run. 

**_WARNING: Running commands can affect system operations and data. While macOS includes security features to protect users, please use caution - especially with system commands._**

## Siri & Shortcuts

Running Shortcuts is a great way to use Shortkit to control your Mac quickly - without needing any advanced coding experience. Just build using Shortcuts, and launch with Shortkit.

| Name                           |Command                                                              |
|--------------------------------|---------------------------------------------------------------------|
| Siri Voice                     | say Hi my name is Siri                                              |
| Run Shortcut                   | shortcuts run "Shortcut Name"                                       |

## Running Script Files

More advanced users can use Shortkit to run script files to keep things organized and accessible from the menu bar.

1. Create a directory for your scripts (e.g., /Users/username/shortkit_scripts)
2. Save your script to the directory & make it executable (e.g., script_1.sh)
3. Add a new command in Shortkit: Name: "Run Script 1" Command: "/Users/username/shortkit_scripts/script_1.sh"
4. Run the script using Shortkit from the menu bar

| Name                           |Command                                                              |
|--------------------------------|---------------------------------------------------------------------|
| Run Script 1                   | /Users/username/shortkit_scripts/script_1.sh                        |

## System Services

**_IMPORTANT NOTE: As of macOS Ventura (13.0) and later, many system service commands are restricted for security reasons. The commands below may not work on newer versions of macOS. Always test commands in Terminal first._**

Some examples of system service commands (compatibility varies by macOS version):

| Name                           |Command                                                              |
|--------------------------------|---------------------------------------------------------------------|
| Core Audio                     | launchctl kickstart -kp system/com.apple.audio.coreaudiod           |
| Dock                          | killall Dock                                                        |
| Finder                        | killall Finder                                                      |

## Open Commands

The open command is a reliable way to launch apps, websites, and files:

| Name                           |Command                                                              |
|--------------------------------|---------------------------------------------------------------------|
| Website                        | open "https://google.com"                                           |
| Single App                     | open -a "Safari"                                                    |
| Multiple Apps                  | open -a "Safari" && open -a "Mail" && open -a "Calendar"            |
| Specific File                  | open "/path/to/file.txt"                                           |

## Osascript (AppleScript)

Execute AppleScript commands. These commands generally maintain compatibility across macOS versions:

| Name                           |Command                                                              |
|--------------------------------|---------------------------------------------------------------------|
| Quit App                       | osascript -e 'tell application "Application Name" to quit'          |
| Focus App                      | osascript -e 'tell app "Application Name" to activate'              |
| Empty Trash                    | osascript -e 'tell application "Finder" to empty trash'             |

**_Note: Some system-level AppleScript commands (like restart/shutdown) may require additional permissions or may not work on newer macOS versions._**

## Command Feedback

Shortkit provides both visual and audio feedback for commands:
- Green menu bar icon flash = Success
- Red menu bar icon flash = Failure
- Optional sound effects (configurable in Settings)
- Detailed error messages in the Log tab
