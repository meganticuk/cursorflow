# Contributing to Session Logger

Thank you for your interest in contributing to Session Logger! This document provides guidelines and instructions for contributing.

## Getting Started

1. Fork the repository
2. Clone your fork: `git clone https://github.com/yourusername/session-logger.git`
3. Create a feature branch: `git checkout -b feature/your-feature-name`
4. Make your changes
5. Test on your platform (Windows/macOS/Linux)
6. Commit your changes
7. Push to your fork
8. Create a Pull Request

## Development Setup

### Windows
```powershell
git clone https://github.com/yourusername/session-logger.git
cd session-logger
.\install.ps1
```

### macOS / Linux
```bash
git clone https://github.com/yourusername/session-logger.git
cd session-logger
chmod +x install.sh
./install.sh
```

## Project Structure

```
session-logger/
├── install.ps1              # Windows installer
├── install.sh               # Mac/Linux installer
├── config/
│   └── config.default.json  # Default configuration (version controlled)
├── scripts/
│   ├── windows/             # PowerShell scripts
│   └── unix/                # Bash/Zsh scripts
└── logs/                    # Generated (git-ignored)
```

## Coding Guidelines

### PowerShell Scripts (Windows)

- Use parameter validation
- Include comment-based help
- Handle errors gracefully with try/catch
- Use proper verb-noun naming for functions
- Follow PowerShell best practices
- Test on PowerShell 5.1 and PowerShell 7+

### Bash Scripts (macOS/Linux)

- Use `#!/bin/bash` shebang
- Include `set -euo pipefail` for safety
- Handle both macOS and Linux differences
- Test on both Bash and Zsh when possible
- Use POSIX-compliant syntax where possible
- Include fallbacks for missing commands (jq, python, etc.)

### Configuration

- Never hardcode paths
- Use relative paths from `$ProjectRoot`
- All user-specific config goes in `config/config.json` (git-ignored)
- Default config in `config/config.default.json` (version controlled)

### Cross-Platform Considerations

- Windows uses backslashes, Unix uses forward slashes
- Different command syntax (PowerShell vs Bash)
- Different date formatting commands
- Different transcript/logging mechanisms
- Test on multiple platforms before submitting PR

## Testing

Before submitting a PR, test:

1. **Fresh Installation**
   - Clean install on your platform
   - Verify all directories are created
   - Check config file generation

2. **Basic Functionality**
   - Start logging
   - Execute various commands
   - Stop logging
   - Verify log file created

3. **Viewing Logs**
   - View latest session
   - List all sessions
   - View metadata
   - Follow mode

4. **Edge Cases**
   - Starting when already running
   - Stopping when not running
   - Missing config file
   - Permissions issues

## Pull Request Process

1. **Update Documentation**
   - Update README.md if adding features
   - Add inline comments for complex code
   - Update CHANGELOG.md

2. **Test Cross-Platform**
   - Windows (PowerShell 5.1+)
   - macOS (Bash/Zsh)
   - Linux (Bash/Zsh)

3. **Keep Changes Focused**
   - One feature/fix per PR
   - Clear commit messages
   - Reference related issues

4. **PR Description**
   - Describe what changed
   - Explain why it's needed
   - List testing performed
   - Note any breaking changes

## Feature Requests

Have an idea? Great! Please:

1. Check existing issues first
2. Create a new issue with "Feature Request" label
3. Describe the problem it solves
4. Provide use cases
5. Consider cross-platform implications

## Bug Reports

Found a bug? Help us fix it:

1. Check if it's already reported
2. Create a new issue with "Bug" label
3. Include:
   - OS and version
   - Shell and version
   - Steps to reproduce
   - Expected behavior
   - Actual behavior
   - Relevant log excerpts

## Code of Conduct

- Be respectful and inclusive
- Focus on constructive feedback
- Help newcomers get started
- Keep discussions on topic

## Questions?

- Open an issue with "Question" label
- Check existing discussions
- Review the README.md

## License

By contributing, you agree that your contributions will be licensed under the MIT License.

---

Thank you for contributing! 🎉
