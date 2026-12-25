#ifndef CLI_CONTROL_H
#define CLI_CONTROL_H

// Headless CLI detection and runner (QtCore/QtNetwork only — no GUI / X11 / Wayland required).
// Supports:
//   kvision version [--running] [--json] [--config <path>] [--demo]
//   kvision --version | -v | --help | -h
//   kvision status [--json] [--config <path>] [--demo]
//   kvision remote <status|setup|enable|disable|config|help> [options]
bool isHeadlessCliInvocation(int argc, char *argv[]);
int runHeadlessCli(int argc, char *argv[]);

#endif // CLI_CONTROL_H
