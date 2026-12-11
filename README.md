<br />
<div align="center">
  <a href="https://lucasradouch.com/shortkit">
    <img src="https://lucasradouch.com/assets/images/apps/shortkit.png" alt="Shortkit" width="80" height="80">
  </a>
</div>

# Shortkit

Shortkit is a custom command running tool for macOS.

![Screenshot](https://lucasradouch.com/assets/images/shortkit/shortkit-screenshot.png?)

## System Requirements

* Apple Silicon or Intel® Mac
* macOS v12.4+
* Sufficient user permissions to run each command

## Installation

Download [Shortkit.zip](https://github.com/lucasradouch/Shortkit/releases/latest/download/Shortkit.zip) or get it from [lucasradouch.com/shortkit](https://lucasradouch.com/shortkit).

The zip is not signed with an Apple certificate. Unzip it, then right-click Shortkit and choose Open the first time.

## How to Use Shortkit

### General

Use the Shortkit menu bar icon to access commands and open the App Preferences. The icon provides visual feedback when commands run:
- Green flash indicates successful execution
- Red flash indicates command failure

### Startup Configuration

To have Shortkit launch automatically with your Mac:
1. Open Preferences from the menu bar icon
2. Go to the Settings tab
3. Click "Open System Settings"
4. Add Shortkit to your login items

### Adding Commands

1. Open Preferences from the menu bar icon
2. Navigate to the Commands tab
3. Click the plus (+) button to add a new command
4. Enter a display name and the command to run
5. Drag rows to reorder them in the menu

Example commands:

| Name                           | Command                                                        |
|--------------------------------|----------------------------------------------------------------|
| Say Hi                         | say hi                                                         |
| Open Google                    | open "https://google.com"                                      |
| Shortcut 1                     | shortcuts run "Shortcut 1"                                     |
| Open Apps                      | open -a "Mail" && open -a "Calendar"                           |
| Run Script                     | /Users/username/shortkit_scripts/script_1.sh                   |

### Command Directory

For detailed examples and command suggestions, see the [Shortkit Command Directory](https://github.com/lucasradouch/Shortkit/blob/main/CommandDirectory.md).

### Running Scripts

To run script files through Shortkit:

1. Create a scripts directory (e.g., /Users/username/shortkit_scripts)
2. Save your script and make it executable
3. Add a command in Shortkit pointing to your script
4. Run it from the menu bar

### Command Feedback

Shortkit provides multiple forms of feedback:
- Visual feedback via menu bar icon color
- Optional sound effects (configurable in Settings)
- Detailed execution log in the Log tab
- Error messages for failed commands

### Profiles

Manage your command configurations using profiles:

1. Create a profiles directory (e.g., /Users/username/shortkit_profiles)
2. In Settings tab:
   - Click "Export Profile" to save current configuration
   - Click "Import Profile" to load a saved configuration

### Limitations

- No interactive shell window (commands requiring user input will fail)
- Password-protected commands are not supported
- Some system commands may be restricted on newer macOS versions
- Commands require appropriate user permissions

### Troubleshooting

If commands fail to run:

1. Check the Log tab for detailed error messages
2. Try running the command in Terminal first
3. Verify macOS compatibility (especially for system commands)
4. Ensure you have necessary permissions
5. Restart Shortkit or your Mac if needed

### Uninstallation

To uninstall Shortkit:
1. Quit the app
2. Remove it from Login Items if configured
3. Move the app to trash

## Community

### Contribute

Have suggestions or found a bug? Please:
- Report issues on GitHub
- Share interesting use cases
- Suggest new features

All contributions are welcome under the official Shortkit [LICENSE](https://github.com/lucasradouch/Shortkit/blob/main/LICENSE).

### Contact

Lucas Radouch

𝕏 - [@lucasradouch](https://x.com/lucasradouch)  
Email - [dev@lucasradouch.com](mailto:dev@lucasradouch.com)
